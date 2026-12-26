function debugPrint(_) end

debugPrint("Self View Analytics 10-19-2022__1")

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Analytics = ({})
Analytics.__index = Analytics

Analytics.INFO = "info"
Analytics.WARNING = "warning"
Analytics.ERROR = "error"

local currentCtx = "SelfView"

function Analytics.new(impl)
	if not impl then
		impl = RbxAnalyticsService
	end

	assert(impl, "Analytics impl must not be nil.")

	local self = { _impl = impl }

	return setmetatable(self, Analytics)
end

local function stub() end

function Analytics.stubService()
	return {
		SetRBXEvent = stub,
		SetRBXEventStream = stub,
		SendEventDeferred = stub,
		ReportCounter = stub,
		ReportStats = stub,
		ReportInfluxSeries = stub,
		GetSessionId = stub,
	}
end

function Analytics:setImpl(impl)
	self._impl = impl
end

function Analytics:_report(p, p2, _, p3)
	local text = "client"

	if RunService:IsStudio() then
		text = "studio"
	end

	self._impl:SendEventDeferred(text, p, p2, p3)
end

function Analytics:reportMicState(state)
	debugPrint(
		"Self View: Analytics:reportMicState, newState: " .. tostring(state) .. ",universeid: "
			.. tostring(game.GameId) .. ",pid: " .. tostring(game.PlaceId) .. ",uid: "
			.. tostring(Players.LocalPlayer.UserId) .. ",sessionid: " .. tostring(self._impl:GetSessionId())
	)
	self:_report(currentCtx, "inExperienceMicState", tostring(state), {
		state = state,
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		uid = tostring(Players.LocalPlayer.UserId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
	})
end

function Analytics:reportCamState(state)
	debugPrint(
		"Self View: Analytics:reporCamState, newState: " .. tostring(state) .. ",universeid: "
			.. tostring(game.GameId) .. ",pid: " .. tostring(game.PlaceId) .. ",uid: "
			.. tostring(Players.LocalPlayer.UserId) .. ",sessionid: " .. tostring(self._impl:GetSessionId())
	)
	self:_report(currentCtx, "inExperienceCamState", tostring(state), {
		state = state,
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		uid = tostring(Players.LocalPlayer.UserId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
	})
end

function Analytics:reportSelfViewEnabledInCoreGuiState(state)
	debugPrint(
		"Self View: Analytics:reportSelfViewEnabledInCoreGuiState, newState: " .. tostring(state) .. ",universeid: "
			.. tostring(game.GameId) .. ",pid: " .. tostring(game.PlaceId) .. ",sessionid: "
			.. tostring(self._impl:GetSessionId())
	)
	self:_report("SelfView", "enabledinCoreGuiState", tostring(state), {
		state = state,
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
	})
end

function Analytics:reportSelfViewSessionStarted(
	x,
	y,
	width,
	height,
	x_relative,
	y_relative,
	width_relative,
	height_relative
)
	debugPrint(
		"Self View: Analytics:reportSelfViewSessionStarted,universeid: " .. tostring(game.GameId) .. ",pid: "
			.. tostring(game.PlaceId) .. ",sessionid: " .. tostring(self._impl:GetSessionId()) .. ",x: " .. tostring(x)
			.. ",y: " .. tostring(y) .. ",width: " .. tostring(width) .. ",height: " .. tostring(height)
			.. ",x_relative: " .. tostring(x_relative) .. ",y_relative: " .. tostring(y_relative) .. ",width_relative: "
			.. tostring(width_relative) .. ",height_relative: " .. tostring(height_relative)
	)
	self:_report("SelfView", "sessionStarted", "true", {
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
		x = tostring(x),
		y = tostring(y),
		width = tostring(width),
		height = tostring(height),
		x_relative = tostring(x_relative),
		y_relative = tostring(y_relative),
		width_relative = tostring(width_relative),
		height_relative = tostring(height_relative),
	})

	RbxAnalyticsService:AddGlobalPointsField("feature/avatarChat/selfViewOn", 1)
end

function Analytics:reportSelfViewSessionStopped()
	debugPrint(
		"Self View: Analytics:reportSelfViewSessionStopped,universeid: " .. tostring(game.GameId) .. ",pid: "
			.. tostring(game.PlaceId) .. ",sessionid: " .. tostring(self._impl:GetSessionId())
	)
	self:_report("SelfView", "sessionStopped", "true", {
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
	})

	RbxAnalyticsService:AddGlobalPointsField("feature/avatarChat/selfViewOn", 0)
end

function Analytics:reportUserAccountSettings(videoenabled: boolean, audioenabled: boolean)
	debugPrint(
		"Self View: Analytics:reportUserAccountSettings,universeid: " .. tostring(game.GameId) .. ",pid: "
			.. tostring(game.PlaceId) .. ",sessionid: " .. tostring(self._impl:GetSessionId())
			.. ",userAccount_videoEnabled: " .. tostring(videoenabled) .. ",userAccount_audioEnabled: "
			.. tostring(audioenabled)
	)
	self:_report("SelfView", "userAccountSettings", "true", {
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
		videoenabled = tostring(videoenabled),
		audioenabled = tostring(audioenabled),
	})
end

function Analytics:reportExperienceSettings(placeenabled: boolean, videoenabled: boolean, audioenabled: boolean)
	debugPrint(
		"Self View: Analytics:reportExperienceSettings,universeid: " .. tostring(game.GameId) .. ",pid: "
			.. tostring(game.PlaceId) .. ",sessionid: " .. tostring(self._impl:GetSessionId())
			.. ",experienceSettings_placeEnabled: " .. tostring(placeenabled) .. ",experienceSettings_videoEnabled: "
			.. tostring(videoenabled) .. ",experienceSettings_audioEnabled: " .. tostring(audioenabled)
	)
	self:_report("SelfView", "experienceSettings", "true", {
		universeid = tostring(game.GameId),
		pid = tostring(game.PlaceId),
		sessionid = tostring(self._impl:GetPlaySessionId()),
		placeenabled = tostring(placeenabled),
		videoenabled = tostring(videoenabled),
		audioenabled = tostring(audioenabled),
	})
end

function Analytics:setLastCtx(lastCtx)
	currentCtx = lastCtx
end

return Analytics