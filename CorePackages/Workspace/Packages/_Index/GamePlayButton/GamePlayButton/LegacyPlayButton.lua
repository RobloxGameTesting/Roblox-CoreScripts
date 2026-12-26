local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local t = require(parent.t)
local PlayButtonStates = require(script.Parent.PlayButtonStates)
local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ComboButton = UIBlox.App.Button.ComboButton
local withLocalization = require(parent.Localization).withLocalization

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagLuaAppPlayButtonLoadingPrimary = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingPrimary
local getFFlagUIBloxUseFoundationButton = require(parent.SharedFlags).UIBlox.GetFFlagUIBloxUseFoundationButton

local FFlagLuaAppPlayButtonOptOutFoundationButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonOptOutFoundationButton

local FFlagLuaAppPlayLoadingClickTelemetryMobile = require(parent.SharedFlags).FFlagLuaAppPlayLoadingClickTelemetryMobile
local FFlagLuaAppTextOnlyPlayButton = require(parent.SharedFlags).FFlagLuaAppTextOnlyPlayButton
local FFlagLuaAppIconTextPlayButton = require(parent.SharedFlags).FFlagLuaAppIconTextPlayButton
local FFlagLuaAppUpdatePlayButtonText = require(parent.SharedFlags).FFlagLuaAppUpdatePlayButtonText
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess

local Images = UIBlox.App.ImageSet.Images

local iconscommonplay = Images["icons/common/play"]
local iconsstatusunavailable = Images["icons/status/unavailable"]
local iconscommonrobux = Images["icons/common/robux"]
local iconsactionstruncationCollapse = Images["icons/actions/truncationCollapse"]

local LegacyPlayButton = Roact.PureComponent:extend("PlayButton")

LegacyPlayButton.validateProps = t.strictInterface({
	price = t.number,
	localizedFiatPrice = t.string,
	playButtonState = t.string,
	onPlayButtonActivated = t.callback,
	onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then t.callback else nil,
	Size = t.optional(t.UDim2),
	LayoutOrder = t.optional(t.number),
	testId = t.optional(t.string),
})

function LegacyPlayButton:renderWithLocalization(data)
	local size = self.props.Size
	local layoutOrder = self.props.LayoutOrder
	local price = self.props.price
	local playButtonState = self.props.playButtonState
	local onPlayButtonActivated = self.props.onPlayButtonActivated
	local onPlaySquadButtonActivated = self.props.onPlaySquadButtonActivated

	local isLoading = false
	local isDisabled = false
	local v = if GetFFlagIsSquadEnabled() then false else nil
	local isDisabled2 = if GetFFlagIsSquadEnabled() then false else nil

	local buttonType, icon, text
	if playButtonState == PlayButtonStates.Loading then
		buttonType = if FFlagLuaAppPlayButtonLoadingPrimary then ButtonType.PrimaryContextual else ButtonType.Secondary
		isLoading = true
	elseif playButtonState == PlayButtonStates.Playable then
		buttonType = ButtonType.PrimaryContextual
		if FFlagLuaAppTextOnlyPlayButton or FFlagLuaAppIconTextPlayButton then
			text = if FFlagLuaAppUpdatePlayButtonText then data.play else data.join
		end

		if not FFlagLuaAppTextOnlyPlayButton then
			icon = iconscommonplay
		end
	elseif GetFFlagIsSquadEnabled() and playButtonState == PlayButtonStates.PlayableWithParty then
		icon = iconscommonplay
		text = data.joinWithParty
		v = true
	elseif GetFFlagIsSquadEnabled() and playButtonState == PlayButtonStates.WaitingForParty then
		icon = iconscommonplay
		text = data.waitingForParty
		isDisabled = true
		isDisabled2 = true
		v = true
	elseif playButtonState == PlayButtonStates.PaidAccess then
		buttonType = ButtonType.PrimaryContextual
		icon = iconscommonrobux
		text = tostring(price)
	elseif playButtonState == PlayButtonStates.FiatPaidAccess then
		buttonType = ButtonType.PrimaryContextual
		text = self.props.localizedFiatPrice
	elseif playButtonState == PlayButtonStates.DemoMode then
		buttonType = ButtonType.PrimarySystem
		text = data.playDemo
	elseif FFlagLuaAppPlayButtonPrivatePT and playButtonState == PlayButtonStates.Playtest then
		buttonType = ButtonType.PrimarySystem
		text = data.playtest
	elseif playButtonState == PlayButtonStates.ActionNeeded then
		buttonType = ButtonType.PrimaryContextual
		text = data.unlock
	elseif playButtonState == PlayButtonStates.UnplayableOther then
		buttonType = ButtonType.Secondary
		icon = iconsstatusunavailable
		text = data.unavailable
		isDisabled = true
	elseif FFlagEnableGameJoinEarlyAccess and playButtonState == PlayButtonStates.EarlyAccessLocked then
		buttonType = ButtonType.Secondary
		text = data.unavailable
		isDisabled = true
	else
		error("invalid play button state!")
	end

	if GetFFlagIsSquadEnabled() and v then
		return Roact.createElement(ComboButton, {
			layoutOrder = layoutOrder,
			size = size,
			button = {
				icon = icon,
				text = text,
				isDisabled = isDisabled,
				onActivated = if not isDisabled then onPlayButtonActivated else function() end,
			},
			overflow = {
				icon = iconsactionstruncationCollapse,
				isDisabled = isDisabled2,
				onActivated = if not isDisabled2 then onPlaySquadButtonActivated else function() end,
			},
			testId = self.props.testId,
		})
	end
	local playButton = Roact.createElement(Button, {
		size = if FFlagLuaAppPlayLoadingClickTelemetryMobile then UDim2.fromScale(1, 1) else size,
		layoutOrder = layoutOrder,
		isLoading = isLoading,
		icon = icon,
		text = text,
		buttonType = buttonType,
		userInteractionEnabled = not isDisabled,
		isDisabled = isDisabled,
		onActivated = if not isDisabled then onPlayButtonActivated else function() end,
		[React.Tag] = if self.props.testId then `data-testid={self.props.testId}` else nil,
		DO_NOT_USE_useUIBloxButton =
			if getFFlagUIBloxUseFoundationButton() or FFlagLuaAppPlayButtonOptOutFoundationButton then true else nil,
	})

	if FFlagLuaAppPlayLoadingClickTelemetryMobile then
		return Roact.createElement("Frame", {
			Size = size,
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			PlayButton = playButton,
			LoadingTelemetryClickCatcher = if isLoading
				then Roact.createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 2,
					[Roact.Event.Activated] = onPlayButtonActivated,
				})
				else nil,
		})
	end

	return playButton
end

function LegacyPlayButton:render()
	return withLocalization({
		join = "Feature.ExperienceDetails.PlayButtonText.ActionNeeded",
		play = (FFlagLuaAppTextOnlyPlayButton or FFlagLuaAppIconTextPlayButton)
			and FFlagLuaAppUpdatePlayButtonText
			and "Feature.ExperienceDetails.PlayButtonText.Play"
			or nil,
		unlock = "Feature.ExperienceDetails.PlayButtonText.Unlock",
		joinWithParty = "Feature.Squads.Action.JoinWithParty",
		unavailable = "Feature.ExperienceDetails.PlayButtonText.Unavailable",
		waitingForParty = "Feature.Squads.Action.WaitingForParty",
		playDemo = "Feature.ExperienceDetails.PlayButtonText.PlayDemo",

		playtest = FFlagLuaAppPlayButtonPrivatePT and "Feature.ExperienceDetails.PlayButtonText.Playtest" or nil,
	})(function(data)
		return self:renderWithLocalization(data)
	end)
end

return LegacyPlayButton