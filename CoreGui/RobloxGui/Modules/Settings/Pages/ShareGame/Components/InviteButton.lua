local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)

local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame
local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable
local Constants = require(ShareGame.Constants)
local RectangleButton = require(ShareGame.Components.RectangleButton)
local Theme = require(RobloxGui.Modules.Settings.Theme)

local font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
local textSize = Theme.textSize(19)
local InviteStatus = Constants.InviteStatus

local byInviteStatus = {
	[InviteStatus.Success] = "Feature.SettingsHub.Label.Invited",
	[InviteStatus.Moderated] = "Feature.SettingsHub.Label.Moderated",
	[InviteStatus.Pending] = "Feature.SettingsHub.Label.Sending",
}

local getTranslator = require(ShareGame.getTranslator)
local translator = getTranslator()

local InviteButton = Roact.PureComponent:extend("InviteButton")

function InviteButton:render()
	local anchorPoint = self.props.anchorPoint
	local position = self.props.position
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder
	local zIndex = self.props.zIndex
	local onInvite = self.props.onInvite

	local inviteStatus = self.props.inviteStatus

	if not inviteStatus or inviteStatus == InviteStatus.Failed then
		local props = Immutable.Set(self.props, "onClick", function()
			onInvite()
		end)

		return Roact.createElement(RectangleButton, props, {
			InviteText = Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Font = font,
				Text = translator:FormatByKey("Feature.SettingsHub.Action.InviteFriend"),
				TextSize = textSize,
				TextColor3 = Constants.Color.WHITE,
				ZIndex = zIndex,
			}),
		})
	end
	local v = byInviteStatus[inviteStatus] or "Feature.SettingsHub.Label.Moderated"

	return Roact.createElement("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = anchorPoint,
		Position = position,
		Size = size,
		Font = font,
		Text = translator:FormatByKey(v),
		TextSize = textSize,
		TextColor3 = Constants.Color.WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
	})
end

return InviteButton