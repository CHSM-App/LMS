-- 016_student_expiry_notice: remember when the student was told their access ended (one notice per end date).
IF COL_LENGTH('dbo.student_subscriptions', 'expiry_notified_at') IS NULL
  ALTER TABLE dbo.student_subscriptions ADD expiry_notified_at DATETIME2(3) NULL;
GO
