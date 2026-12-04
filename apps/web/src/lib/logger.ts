export interface LogFields {
  [key: string]: unknown;
}

export function logInfo(event: string, fields: LogFields = {}): void {
  console.log(
    JSON.stringify({
      level: 'info',
      event,
      timestamp: new Date().toISOString(),
      ...fields,
    }),
  );
}

export function logError(event: string, err: unknown, fields: LogFields = {}): void {
  const errorMessage = err instanceof Error ? err.message : String(err);
  console.error(
    JSON.stringify({
      level: 'error',
      event,
      timestamp: new Date().toISOString(),
      errorMessage,
      ...fields,
    }),
  );
}
