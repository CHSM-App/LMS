-- 015_teacher_trial_plan: a new teacher gets a one-month "trial" subscription (the plan list gains 'trial').
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_teacher_subs_plan')
  ALTER TABLE dbo.teacher_subscriptions DROP CONSTRAINT CK_teacher_subs_plan;
GO
ALTER TABLE dbo.teacher_subscriptions ADD CONSTRAINT CK_teacher_subs_plan
  CHECK (plan_type IN ('trial','monthly','quarterly','half_yearly','yearly','custom'));
GO
