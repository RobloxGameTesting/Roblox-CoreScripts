local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Modules = game:GetService("CoreGui").RobloxGui.Modules

local Roact = require(CorePackages.Packages.Roact)

local Theme = require(Modules.Settings.Theme)

local ShareGame = Modules.Settings.Pages.ShareGame

local ConversationDetails = require(ShareGame.Components.ConversationDetails)
local ConversationThumbnail = require(ShareGame.Components.ConversationThumbnail)

local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local InviteButton = require(ShareGame.Components.InviteButton)

local Constants = require(ShareGame.Constants)
local InviteStatus = Constants.InviteStatus

local ConversationEntry = Roact.PureComponent:extend("ConversationEntry")

function ConversationEntry:init()
	self.eventStream = eventStream.new(RbxAnalyticsService)

	function self.onInvite()
		local inviteStatus = self.props.inviteStatus
		if inviteStatus and inviteStatus ~= InviteStatus.Failed then
			return
		end

		local analytics = self.props.analytics
		local users = self.props.users
		local inviteUser = self.props.inviteUser

		if #users == 1 then
			local function fn(p)
				if not p then
					return
				end

				local list = {}
				for _, user in pairs(users) do
					table.insert(list, user.id)
				end

				local localPlayer = Players.LocalPlayer
				analytics:onActivatedInviteSent(localPlayer.UserId, p.conversationId, list)
			end

			local function fn2() end
			inviteUser(users[1].id):andThen(fn, fn2)
		end
	end
end

function ConversationEntry:render()
	local visible = self.props.visible
	local layoutOrder = self.props.layoutOrder
	local zIndex = self.props.zIndex
	local size = self.props.size
	local subtitle = self.props.subtitle
	local title = self.props.title
	local users = self.props.users
	local inviteStatus = self.props.inviteStatus

	local presence = self.props.presence

	return Roact.createElement("ImageButton", {
		Visible = visible,
		Selectable = true,
		BackgroundColor3 = Theme.color("PlayerRowFrame"),
		BackgroundTransparency = Theme.transparency("PlayerRowFrame", 1),
		ImageTransparency = 0,
		ScaleType = Enum.ScaleType.Stretch,
		SliceCenter = Rect.new(),
		Size = size,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		[Roact.Event.Activated] = self.onInvite,
	}, {
		UICorner = Roact.createElement("UICorner", {
			CornerRadius = Theme.MenuContainerCornerRadius,
		}) or nil,
		UIPadding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
		}),

		Thumbnail = Roact.createElement(ConversationThumbnail, {
			users = users,
			size = UDim2.new(0, 32, 0, 32),
			layoutOrder = 0,
			zIndex = zIndex,
		}),
		Details = Roact.createElement(ConversationDetails, {
			title = title,
			subtitle = subtitle,
			presence = presence,
			size = UDim2.new(1, -125, 1, 0),
			layoutOrder = 1,
			zIndex = zIndex,
		}),
		InviteButton = Roact.createElement(InviteButton, {
			size = UDim2.new(0, 69, 1, 0),
			layoutOrder = 2,
			zIndex = zIndex,
			onInvite = self.onInvite,
			inviteStatus = inviteStatus,
		}),
	})
end

return ConversationEntry