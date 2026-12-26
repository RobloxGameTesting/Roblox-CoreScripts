local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics
local Analytics = MomentsCommon.Analytics

local outcome = {
	GalleryOpened = "gallery_opened",
	EducationShown = "education_shown",
	PermissionDenied = "permission_denied",
	ReadError = "read_error",
	GalleryUnavailable = "gallery_unavailable",
	RequestInFlight = "request_in_flight",
}

local function resolveGalleryOutcome(flag: boolean, p: number, permissionDenied: string?)
	if not flag then
		return if permissionDenied == outcome.PermissionDenied then outcome.PermissionDenied else outcome.ReadError
	end
	return if p == 0 then outcome.EducationShown else outcome.GalleryOpened
end

local function logCreationEntryResolved(entryOutcome: string, creationSessionId: string?, p)
	local v = { entryOutcome = entryOutcome }
	if creationSessionId ~= nil then
		v.creationSessionId = creationSessionId
	end
	if FFlagMomentsCreationGalleryExitAnalytics and p ~= nil then
		v.eligibleCaptureCount = tostring(p.eligible)
		v.totalCaptureCount = tostring(p.total)
	end

	Analytics.fireAnalyticsEvent(Analytics.EventNames.MomentCreationEntryResolved, v)
end

return {
	Outcome = outcome,
	resolveGalleryOutcome = resolveGalleryOutcome,
	log = logCreationEntryResolved,
}