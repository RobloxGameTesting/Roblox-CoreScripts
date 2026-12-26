local SessionService = game:GetService("SessionService")

local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)

local ReportAbuseAnalytics = {}
ReportAbuseAnalytics.__index = ReportAbuseAnalytics

ReportAbuseAnalytics.MenuContexts = {
	LegacyMenu = game:DefineFastString("ReportAnalyticsLegacyMenuContext", "ReportAbuseLegacyMenu"),
	LegacySentPage = game:DefineFastString("ReportAnalyticsLegacySentPageContext", "ReportAbuseLegacySentPage"),
	NewMenu = game:DefineFastString("ReportAnalyticsNewMenuContext", "ReportAbuseNewMenu"),
}

ReportAbuseAnalytics.DiagCounters = {
	SuccessfulSubmissionTime = game:DefineFastString(
		"ReportAnalyticsSuccessfulSubmissionTimeStat",
		"SuccessfulSubmissionTime"
	),
	AbandonedSubmissionTime = game:DefineFastString(
		"ReportAnalyticsAbandonedSubmissionTimeStat",
		"AbandonedSubmissionTime"
	),
	SubmittedMethodOfAbuse = game:DefineFastString(
		"ReportAnalyticsSubmittedMethodOfAbuseStat",
		"SubmittedMethodOfAbuse"
	),
}

ReportAbuseAnalytics.ActionNames = {
	FieldChanged = game:DefineFastString("ReportAnalyticsFieldChanged", "FieldChanged"),
	FormSubmitted = game:DefineFastString("ReportAnalyticsFormSubmitted", "FormSubmitted"),
	FormAbandoned = game:DefineFastString("ReportAnalyticsFormAbandoned", "FormAbandoned"),
	ButtonActivated = game:DefineFastString("ReportAnalyticsButtonActivated", "ButtonActivated"),
	InGameAbuseReport = game:DefineFastString("ReportAnalyticsInGameAbuseReport", "InGameAbuseReport"),
}

ReportAbuseAnalytics.SessionConstants = {
	StructuralIdentifier = {
		Level1 = "level1",
		AbuseReport = "AbuseReport",
	},
	Metadata = {
		EntryPoint = "entryPoint",
		DeleteOnGameLeave = "_deleteOnGameLeave",
	},
}

local _ = {
	SUBMIT = 1,
	ABANDON = 2,
}

function ReportAbuseAnalytics.new(eventStreamImpl, diagImpl, context)
	assert(context, "Base context needs to be provided to ReportAbuseAnalytics")

	local self = {
		_eventStreamImpl = eventStreamImpl,
		_diagImpl = diagImpl,
		_context = context,
	}
	setmetatable(self, ReportAbuseAnalytics)

	return self
end

function ReportAbuseAnalytics:reportFormSubmitted(timeToComplete, methodOfAbuse, options)
	local text = self._context .. "_" .. ReportAbuseAnalytics.DiagCounters.SuccessfulSubmissionTime
	local text2 = self._context .. "_" .. ReportAbuseAnalytics.DiagCounters.SubmittedMethodOfAbuse .. "_"
		.. methodOfAbuse

	options = Cryo.Dictionary.join(options or {}, {
		timeToComplete = timeToComplete,
		methodOfAbuse = methodOfAbuse,
	})

	self._diagImpl:reportStats(text, timeToComplete)
	self._diagImpl:reportCounter(text2, 1)

	self._eventStreamImpl:sendEventDeferred(
		self._context,
		ReportAbuseAnalytics.ActionNames.FormSubmitted,
		options
	)
end

function ReportAbuseAnalytics:reportFormAbandoned(timeToExit, options)
	local text = self._context .. "_" .. ReportAbuseAnalytics.DiagCounters.AbandonedSubmissionTime

	options = Cryo.Dictionary.join(options or {}, { timeToExit = timeToExit })

	self._diagImpl:reportStats(text, timeToExit)
	self._eventStreamImpl:sendEventDeferred(
		self._context,
		ReportAbuseAnalytics.ActionNames.FormAbandoned,
		options
	)
end

function ReportAbuseAnalytics:reportAnalyticsFieldChanged(options)
	self._eventStreamImpl:sendEventDeferred(
		self._context,
		ReportAbuseAnalytics.ActionNames.FieldChanged,
		options or {}
	)
end

function ReportAbuseAnalytics:reportButtonClick(options)
	self._eventStreamImpl:sendEventDeferred(
		self._context,
		ReportAbuseAnalytics.ActionNames.ButtonActivated,
		options or {}
	)
end

function ReportAbuseAnalytics:reportInGameAbuseReportInteraction(data)
	local flag = data.interactionType == 1
	local submissionTime = ReportAbuseAnalytics.DiagCounters.AbandonedSubmissionTime
	if flag then
		submissionTime = ReportAbuseAnalytics.DiagCounters.SuccessfulSubmissionTime

		local text = self._context .. "_" .. ReportAbuseAnalytics.DiagCounters.SubmittedMethodOfAbuse .. "_"
			.. data.inferredTypeofabuseSelection

		self._diagImpl:reportCounter(text, 1)
	end

	local text = self._context .. "_" .. submissionTime
	self._diagImpl:reportStats(text, data.timeSpentMs)

	self._eventStreamImpl:sendEventDeferred(self._context, ReportAbuseAnalytics.ActionNames.InGameAbuseReport, data)
end

function ReportAbuseAnalytics:reportEventAndIncrement(p, options)
	self._diagImpl:reportCounter(self._context .. "_" .. p, 1)
	self._eventStreamImpl:sendEventDeferred(self._context, p, options or {})
end

function ReportAbuseAnalytics:startAbuseReportSession(p)
	local sessionExists = SessionService:SessionExists(ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport)

	if not sessionExists then
		SessionService:SetSession(
			ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.Level1,
			ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport,
			ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport
		)
	end

	local metadata = SessionService:GetMetadata(
		ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport,
		ReportAbuseAnalytics.SessionConstants.Metadata.EntryPoint
	)
	if not metadata then
		SessionService:SetMetadata(
			ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport,
			ReportAbuseAnalytics.SessionConstants.Metadata.EntryPoint,
			p
		)
	end

	SessionService:SetMetadata(
		ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport,
		ReportAbuseAnalytics.SessionConstants.Metadata.DeleteOnGameLeave,
		"True"
	)
end

function ReportAbuseAnalytics:getAbuseReportSessionEntryPoint()
	local sessionExists = SessionService:SessionExists(ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport)
	if sessionExists then
		local metadata = SessionService:GetMetadata(
			ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport,
			ReportAbuseAnalytics.SessionConstants.Metadata.EntryPoint
		)
		return metadata
	end

	return ""
end

function ReportAbuseAnalytics:endAbuseReportSession()
	local sessionExists = SessionService:SessionExists(ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport)

	if sessionExists then
		SessionService:RemoveSession(ReportAbuseAnalytics.SessionConstants.StructuralIdentifier.AbuseReport)
	end
end

return ReportAbuseAnalytics