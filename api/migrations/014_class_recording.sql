-- 014_class_recording: a LiveKit class can be recorded into the recording bucket.
-- recording_egress_id is LiveKit's id of the recording job, recording_key the file path in the bucket
-- (recordings/teacher-<id>/class-<id>-<time>.mp4). Both stay NULL until a recording is started.

IF COL_LENGTH('dbo.live_classes', 'recording_egress_id') IS NULL
  ALTER TABLE dbo.live_classes ADD recording_egress_id VARCHAR(100) NULL, recording_key VARCHAR(300) NULL;
GO
