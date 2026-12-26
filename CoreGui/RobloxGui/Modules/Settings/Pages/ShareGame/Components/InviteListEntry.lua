local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local UIBlox = require(CorePackages.Packages.UIBlox)
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local Constants = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants
local Theme = require(Modules.Settings.Theme)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local GameInviteEvents = require(CorePackages.Workspace.Packages.GameInvite).GameInviteEvents
local ShareGameConstants = require(ShareGame.Constants)
local PresenceUtil = require(ShareGame.PresenceUtil)
local SingleUserThumbnail = require(ShareGame.Components.SingleUserThumbnail)
local InviteButton = require(ShareGame.Components.InviteButton)
local InviteStatus = ShareGameConstants.InviteStatus
local ThrottleFunctionCall = require(ShareGame.ThrottleFunctionCall)

local GetFFlagAbuseReportAnalyticsHasLaunchData = require(Modules.Settings.Flags.GetFFlagAbuseReportAnalyticsHasLaunchData)
local GetFFlagEnableNewInviteSendEndpoint = require(Modules.Flags.GetFFlagEnableNewInviteSendEndpoint)
local GetFFlagThrottleInviteSendEndpoint = require(Modules.Flags.GetFFlagThrottleInviteSendEndpoint)
local GetFIntThrottleInviteSendEndpointDelay = require(Modules.Flags.GetFIntThrottleInviteSendEndpointDelay)

local GetFFlagLuaAppEnableOpenTypeSupport = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local rect = Rect.new(10, 10, 10, 10)

return function(props)
	local user = props.user
	local onInvite = React.useCallback(function()
		local inviteUser = props.inviteUser
		local inviteStatus = props.inviteStatus
		local analytics = props.analytics
		if inviteStatus and inviteStatus ~= InviteStatus.Failed then
			return
		end

		local function fn(p)
			if not p then
				return
			end

			local list = { user.id }
			if Players.LocalPlayer and p then
				local localPlayer = Players.LocalPlayer
				analytics:onActivatedInviteSent(localPlayer.UserId, p.conversationId, list)
			end
		end

		if GetFFlagEnableNewInviteSendEndpoint() then
			local flag = props.launchData ~= nil and props.launchData ~= ""
			analytics:sendEvent(props.trigger, GameInviteEvents.SendInvite, {
				recipient = user.id,
				isLaunchDataProvided = if GetFFlagAbuseReportAnalyticsHasLaunchData() then flag else nil,
			})

			inviteUser(user.id, analytics, props.trigger, props.inviteMessageId, props.launchData):andThen(
				fn,
				function() end
			)
		else
			inviteUser(user.id):andThen(fn, function() end)
		end
	end, {
		props.inviteUser,
		props.inviteStatus,
		props.analytics,
		user,
	})

	if GetFFlagThrottleInviteSendEndpoint() then
		onInvite = React.useCallback(ThrottleFunctionCall(GetFIntThrottleInviteSendEndpointDelay(), onInvite), {
			onInvite,
		})
	end

	if not props.visible then
		return
	end

	return React.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 0, 60),
		ScaleType = Enum.ScaleType.Stretch,
		SliceCenter = rect,
		BackgroundColor3 = Theme.color("PlayerRowFrame"),
		BackgroundTransparency = Theme.transparency("PlayerRowFrame", 1),
		ImageTransparency = 0.85,
		LayoutOrder = props.layoutOrder,
		[ReactRoblox.Event.Activated] = if props.isFullRowActivatable then onInvite else nil,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = Theme.MenuContainerCornerRadius,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingRight = UDim.new(0, 16),
			PaddingLeft = UDim.new(0, 8),
		}),
		Thumbnail = React.createElement(SingleUserThumbnail, {
			user = user,
			size = UDim2.new(0, 44, 0, 44),
			position = UDim2.new(0, 0, 0.5, 0),
			anchorPoint = Vector2.new(0, 0.5),
		}),
		UserInfo = React.createElement("Frame", {
			Position = UDim2.new(0, 44, 0, 0),
			Size = UDim2.new(1, -118, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			Padding = React.createElement("UIPadding", { PaddingLeft = UDim.new(0, 8) }),
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
			}),
			DisplayNameWrapper = React.createElement("Frame", {
				Size = UDim2.new(0, 0, 0, 16),
				BackgroundTransparency = 1,
			}, {
				PresenceIconLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}),
				Icon = PresenceUtil.GetIcon(user.presence),
				DisplayName = React.createElement("TextLabel", {
					Size = UDim2.new(0, 0, 0, 16),
					Text = user.displayName,
					TextSize = 16,
					TextColor3 = Constants.COLORS.WHITE,
					Font = AppFonts.default:getMedium(),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 2,
				}),
			}),
			Username = React.createElement("TextLabel", {
				Size = UDim2.new(0, 0, 0, 16),
				Text = "@" .. user.name,
				TextSize = 16,
				TextColor3 = Constants.COLORS.PUMICE,
				Font = AppFonts.default:getDefault(),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				OpenTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,
			}),
		}),

		InviteButton = React.createElement(InviteButton, {
			size = UDim2.new(0, 66, 0, 36),
			position = UDim2.new(1, 0, 0.5, 0),
			anchorPoint = Vector2.new(1, 0.5),
			onInvite = onInvite,
			inviteStatus = props.inviteStatus,
		}),
	})
end