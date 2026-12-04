import { z } from '@hono/zod-openapi';

export const AuthProviderSchema = z.enum(['apple', 'google', 'email']).openapi('AuthProvider');

export const PrivacyModeSchema = z
  .enum(['on_device_only', 'on_device_preferred', 'cloud_assisted'])
  .openapi('PrivacyMode');

export const CognitiveLoadSchema = z
  .enum(['deep_creative', 'analytical', 'routine_admin'])
  .openapi('CognitiveLoad');

export const EnergyLevelSchema = z.enum(['low', 'medium', 'high']).openapi('EnergyLevel');

export const DrainRatingSchema = z.enum(['low', 'medium', 'high']).openapi('DrainRating');

export const FocusWindowStatusSchema = z
  .enum(['in_progress', 'completed', 'ended_early'])
  .openapi('FocusWindowStatus');

export const InterruptionCategorySchema = z
  .enum(['call_meeting', 'message_email', 'person_walkup', 'internal_urge', 'other'])
  .openapi('InterruptionCategory');

export const OpenLoopStatusSchema = z
  .enum(['open', 'resolved', 'scheduled', 'dismissed'])
  .openapi('OpenLoopStatus');

export const BlockRulePlatformSchema = z
  .enum(['ios', 'android', 'all'])
  .openapi('BlockRulePlatform');

export const BlockRuleModeSchema = z
  .enum(['focus_window', 'scheduled_interval'])
  .openapi('BlockRuleMode');

export const SuggestionTypeSchema = z
  .enum([
    'window_sizing',
    'peak_scheduling',
    'app_block_interval',
    'break_restoration',
    'open_loop_batching',
  ])
  .openapi('SuggestionType');

export const SuggestionStatusSchema = z
  .enum(['proposed', 'applied', 'dismissed'])
  .openapi('SuggestionStatus');

export const ResetPromptTypeSchema = z
  .enum(['movement', 'outdoor_or_view', 'hydration_or_nutrition', 'breathing_or_rest'])
  .openapi('ResetPromptType');
