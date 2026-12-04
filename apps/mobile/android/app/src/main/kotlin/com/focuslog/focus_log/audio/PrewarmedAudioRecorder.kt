package com.focuslog.focus_log.audio

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.SystemClock
import androidx.core.content.ContextCompat
import com.focuslog.focus_log.AudioCaptureApi
import com.focuslog.focus_log.AudioCaptureResult
import com.focuslog.focus_log.FlutterError
import com.focuslog.focus_log.NativeBridgeCallbackApi
import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread
import kotlin.math.sqrt
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

/**
 * Pre-warmed PCM16 WAV [AudioRecord] implementation targeting <300 ms
 * interruption capture start (QA-09) with silence auto-stop and 15 s cap (QA-10).
 */
class PrewarmedAudioRecorder(
  private val context: Context,
  private val callbackApi: NativeBridgeCallbackApi? = null,
) : AudioCaptureApi {

  companion object {
    private const val SAMPLE_RATE_HZ = 16_000
    private const val CHANNELS = 1
    private const val BITS_PER_SAMPLE = 16
    private const val WAV_HEADER_BYTES = 44
    private const val MAX_AUDIO_BYTES = 2 * 1024 * 1024
    private const val SPEECH_RMS_THRESHOLD = 350.0
  }

  private val lock = Any()
  private var audioRecord: AudioRecord? = null
  private var bufferSizeBytes: Int = 0
  private var workerThread: Thread? = null
  private val isRecording = AtomicBoolean(false)

  private var currentFile: File? = null
  private var currentStartElapsedMs: Long = 0L
  private var currentStartLatencyMs: Long = 0L
  private var currentBytesWritten: Int = 0
  private var stoppedBySilence: Boolean = false
  private var hitMaxDuration: Boolean = false

  private fun hasMicPermission(): Boolean {
    return ContextCompat.checkSelfPermission(
      context,
      Manifest.permission.RECORD_AUDIO,
    ) == PackageManager.PERMISSION_GRANTED
  }

  private fun buildAudioRecordLocked(): AudioRecord {
    val minBuffer = AudioRecord.getMinBufferSize(
      SAMPLE_RATE_HZ,
      AudioFormat.CHANNEL_IN_MONO,
      AudioFormat.ENCODING_PCM_16BIT,
    )
    bufferSizeBytes = maxOf(minBuffer * 2, SAMPLE_RATE_HZ)
    val record = AudioRecord(
      MediaRecorder.AudioSource.VOICE_RECOGNITION,
      SAMPLE_RATE_HZ,
      AudioFormat.CHANNEL_IN_MONO,
      AudioFormat.ENCODING_PCM_16BIT,
      bufferSizeBytes,
    )
    if (record.state != AudioRecord.STATE_INITIALIZED) {
      record.release()
      throw FlutterError("AUDIO_INIT_FAILED", "Unable to initialize AudioRecord", null)
    }
    return record
  }

  override suspend fun prewarmRecorder(): Long {
    if (!hasMicPermission()) {
      throw FlutterError("MIC_PERMISSION_DENIED", "Microphone permission is required", null)
    }
    val startMs = SystemClock.elapsedRealtime()
    synchronized(lock) {
      if (audioRecord == null) {
        audioRecord = buildAudioRecordLocked()
      }
    }
    return SystemClock.elapsedRealtime() - startMs
  }

  override suspend fun startInterruptionCapture(
    maxDurationSec: Long,
    silenceTimeoutMs: Long,
  ): Long {
    if (!hasMicPermission()) {
      throw FlutterError("MIC_PERMISSION_DENIED", "Microphone permission is required", null)
    }

    val t0 = SystemClock.elapsedRealtime()
    val outputDir = File(context.cacheDir, "interruptions").apply { mkdirs() }
    val outFile = File(outputDir, "intr_${System.currentTimeMillis()}.wav")

    synchronized(lock) {
      if (isRecording.get()) {
        stopLocked()
      }
      val record = audioRecord ?: buildAudioRecordLocked().also { audioRecord = it }

      RandomAccessFile(outFile, "rw").use { raf ->
        raf.setLength(0L)
        raf.write(ByteArray(WAV_HEADER_BYTES))
      }

      currentFile = outFile
      currentBytesWritten = 0
      stoppedBySilence = false
      hitMaxDuration = false

      record.startRecording()
      val latencyMs = SystemClock.elapsedRealtime() - t0
      currentStartLatencyMs = latencyMs
      currentStartElapsedMs = SystemClock.elapsedRealtime()
      isRecording.set(true)

      workerThread = thread(start = true, name = "FocusLogAudioCapture") {
        captureLoop(
          record = record,
          outFile = outFile,
          maxDurationMs = maxDurationSec.coerceIn(1L, 60L) * 1000L,
          silenceTimeoutMs = silenceTimeoutMs.coerceAtLeast(500L),
        )
      }

      return latencyMs
    }
  }

  private fun captureLoop(
    record: AudioRecord,
    outFile: File,
    maxDurationMs: Long,
    silenceTimeoutMs: Long,
  ) {
    val buffer = ByteArray(maxOf(bufferSizeBytes / 4, 2048))
    var speechDetected = false
    var lastSpeechMs = SystemClock.elapsedRealtime()
    var autoStopTriggered = false

    RandomAccessFile(outFile, "rw").use { raf ->
      raf.seek(WAV_HEADER_BYTES.toLong())
      while (isRecording.get()) {
        val readBytes = record.read(buffer, 0, buffer.size)
        if (readBytes <= 0) {
          continue
        }

        val remainingBudget = (MAX_AUDIO_BYTES - WAV_HEADER_BYTES) - currentBytesWritten
        if (remainingBudget <= 0) {
          hitMaxDuration = true
          autoStopTriggered = true
          break
        }

        val toWrite = minOf(readBytes, remainingBudget)
        raf.write(buffer, 0, toWrite)
        currentBytesWritten += toWrite

        val nowMs = SystemClock.elapsedRealtime()
        val rms = computePcm16Rms(buffer, toWrite)
        if (rms >= SPEECH_RMS_THRESHOLD) {
          speechDetected = true
          lastSpeechMs = nowMs
        }

        if (nowMs - currentStartElapsedMs >= maxDurationMs) {
          hitMaxDuration = true
          autoStopTriggered = true
          break
        }
        if (speechDetected && nowMs - lastSpeechMs >= silenceTimeoutMs) {
          stoppedBySilence = true
          autoStopTriggered = true
          break
        }
      }
      writeWavHeader(raf, currentBytesWritten)
    }

    if (autoStopTriggered && isRecording.compareAndSet(true, false)) {
      try {
        record.stop()
      } catch (_: IllegalStateException) {
        // Already stopped.
      }
      val result = buildResultSnapshot()
      if (callbackApi != null) {
        CoroutineScope(Dispatchers.Main).launch {
          try {
            callbackApi.onAutoCaptureStopped(result)
          } catch (_: Throwable) {
            // Engine detached.
          }
        }
      }
    }
  }

  override suspend fun stopInterruptionCapture(): AudioCaptureResult {
    synchronized(lock) {
      return stopLocked()
    }
  }

  private fun stopLocked(): AudioCaptureResult {
    val record = audioRecord
    val threadToJoin = workerThread
    isRecording.set(false)
    if (record != null) {
      try {
        if (record.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
          record.stop()
        }
      } catch (_: IllegalStateException) {
        // Ignore stop race.
      }
    }
    if (threadToJoin != null && threadToJoin !== Thread.currentThread()) {
      try {
        threadToJoin.join(800L)
      } catch (_: InterruptedException) {
        Thread.currentThread().interrupt()
      }
    }
    workerThread = null
    return buildResultSnapshot()
  }

  private fun buildResultSnapshot(): AudioCaptureResult {
    val elapsedMs = (SystemClock.elapsedRealtime() - currentStartElapsedMs).coerceAtLeast(0L)
    val totalBytes = (currentBytesWritten + WAV_HEADER_BYTES).toLong()
    return AudioCaptureResult(
      filePath = currentFile?.absolutePath ?: "",
      durationMs = elapsedMs,
      startLatencyMs = currentStartLatencyMs,
      stoppedBySilence = stoppedBySilence,
      hitMaxDuration = hitMaxDuration,
      bytesWritten = totalBytes,
      mimeType = "audio/wav",
    )
  }

  override fun releaseRecorder() {
    synchronized(lock) {
      stopLocked()
      audioRecord?.release()
      audioRecord = null
    }
  }

  private fun computePcm16Rms(pcm: ByteArray, length: Int): Double {
    val sampleCount = length / 2
    if (sampleCount <= 0) {
      return 0.0
    }
    var sumSquares = 0.0
    var idx = 0
    while (idx + 1 < length) {
      val low = pcm[idx].toInt() and 0xFF
      val high = pcm[idx + 1].toInt()
      val sample = ((high shl 8) or low).toShort().toDouble()
      sumSquares += sample * sample
      idx += 2
    }
    return sqrt(sumSquares / sampleCount)
  }

  private fun writeWavHeader(raf: RandomAccessFile, pcmDataBytes: Int) {
    val byteRate = SAMPLE_RATE_HZ * CHANNELS * BITS_PER_SAMPLE / 8
    val blockAlign = (CHANNELS * BITS_PER_SAMPLE / 8).toShort()
    val header = ByteBuffer.allocate(WAV_HEADER_BYTES).order(ByteOrder.LITTLE_ENDIAN)
    header.put("RIFF".toByteArray(Charsets.US_ASCII))
    header.putInt(36 + pcmDataBytes)
    header.put("WAVE".toByteArray(Charsets.US_ASCII))
    header.put("fmt ".toByteArray(Charsets.US_ASCII))
    header.putInt(16)
    header.putShort(1.toShort())
    header.putShort(CHANNELS.toShort())
    header.putInt(SAMPLE_RATE_HZ)
    header.putInt(byteRate)
    header.putShort(blockAlign)
    header.putShort(BITS_PER_SAMPLE.toShort())
    header.put("data".toByteArray(Charsets.US_ASCII))
    header.putInt(pcmDataBytes)

    raf.seek(0L)
    raf.write(header.array())
  }
}
