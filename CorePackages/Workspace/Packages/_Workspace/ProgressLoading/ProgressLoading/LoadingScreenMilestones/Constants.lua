local host = table.freeze({
	InExperience = "InExperience",
	DeferredJoin = "DeferredJoin",
})

local page = table.freeze({
	TiltLoadingScreen = "TiltLoadingScreen",
	LoadingScreenView = "LoadingScreenView",
})

local abortReason = table.freeze({
	Cancelled = "cancelled",
	VRHandoff = "vr_handoff",
	Unmounted = "unmounted",
	Replaced = "replaced",
	InitializationFailed = "initialization_failed",
})

local outcome = table.freeze({
	Completed = "completed",
	InstrumentationError = "instrumentation_error",
})

local dismissSource = table.freeze({
	NormalReady = "NormalReady",
	DeveloperOverride = "DeveloperOverride",
})

local contentId = table.freeze({
	Title = "Title",
	Creator = "Creator",
	Thumbnail = "Thumbnail",
})

local milestone = table.freeze({
	ScreenVisible = "ScreenVisible",
	ContentVisible = "ContentVisible",
	DismissRequested = "DismissRequested",
	DismissGateReleased = "DismissGateReleased",
	DismissStarted = "DismissStarted",
	ScreenHidden = "ScreenHidden",
})

return table.freeze({
	Host = host,
	Page = page,
	DismissSource = dismissSource,
	ContentId = contentId,
	Milestone = milestone,
	AbortReason = abortReason,
	Outcome = outcome,
	CATEGORY = "ExperienceLoading",
	EVENT_NAME = "ExperienceLoadingScreen",
})