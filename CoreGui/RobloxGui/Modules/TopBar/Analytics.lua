local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local Cryo = require(CorePackages.Packages.Cryo)

local parent = script.Parent
local Constants = require(parent.Constants)
local _fFlagEnableTopBarAnalytics = require(parent.Flags.GetFFlagEnableTopBarAnalytics)()

local Analytics = ({})
Analytics.__index = Analytics

function Analytics.new()
	local self = setmetatable({
		_target = "client",
		_context = "topbar",
		_defaultProps = {
			universeid = tostring(game.GameId),
			placeid = tostring(game.PlaceId),
			sessionid = RbxAnalyticsService:GetSessionId(),
		},
	}, Analytics)

	if rbxAnalyticsServiceExposePlaySessionId then
		self._defaultProps.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	function self._sendEvent(p: string, options)
		local joined = Cryo.Dictionary.join(self._defaultProps, options or {})
		RbxAnalyticsService:SendEventDeferred(self._target, self._context, p, joined)
		return nil
	end

	function self._onButtonActivated(button: string, flag: boolean)
		return self._sendEvent(Constants.Analytics.EventNameTopBarButtonActivated, {
			button = button,
			status = if flag then Constants.Analytics.StatusActive else Constants.Analytics.StatusInactive,
		})
	end

	return self
end

function Analytics:onChatButtonActivated(flag: boolean)
	return self._onButtonActivated(Constants.Analytics.ChatButtonName, flag)
end

function Analytics:onMoreMenuActivated()
	return self._onButtonActivated(Constants.Analytics.MoreMenuButtonName, true)
end

function Analytics:onInventoryActivated(flag: boolean)
	return self._onButtonActivated(Constants.Analytics.InventoryButtonName, flag)
end

function Analytics:onLeaderboardActivated(flag: boolean)
	return self._onButtonActivated(Constants.Analytics.LeaderboardButtonName, flag)
end

function Analytics:onEmotesActivated(flag: boolean)
	return self._onButtonActivated(Constants.Analytics.EmotesButtonName, flag)
end

function Analytics:onShowGamepadNavigationDialog()
	return self._sendEvent(Constants.Analytics.ShowGamepadNavigationDialog)
end

function Analytics:onDismissGamepadNavigationDialog()
	return self._sendEvent(Constants.Analytics.DismissGamepadNavigationDialog)
end

Analytics.default = Analytics.new()
return Analytics