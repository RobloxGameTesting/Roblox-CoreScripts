local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppUseTokenHeightForPlayButton = SharedFlags.FFlagLuaAppUseTokenHeightForPlayButton
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagEnableGameJoinEarlyAccess = SharedFlags.FFlagEnableGameJoinEarlyAccess

local ButtonHeightSizeKeyByInputSize = require(script.Parent.ButtonHeightSizeKeyByInputSize)
local PlayButtonView = require(script.Parent.PlayButtonView)

local function fn() end

local function makePlayButtonProps(
	props,
	playButtonState: string,
	onPlayButtonActivated,
	playButtonCaptureRef,
	loadingCaptureRef,
	fillBehavior,
	layoutOrder: number,
	testId: string?,
	tag: string?,
	flag: boolean?
)
	return {
		tag = tag,
		showEarlyAccessTooltip = if FFlagEnableGameJoinEarlyAccess then flag else nil,
		playButtonState = playButtonState,
		gameProductInfo = props.gameProductInfo,
		localized = props.localized,
		tokens = props.tokens,
		hasJoinTextPlayableButtonIxp = props.hasJoinTextPlayableButtonIxp,
		hasIconPlayButtonIxp = props.hasIconPlayButtonIxp,
		hasPlayButtonLoadingSkeletonIxp = props.hasPlayButtonLoadingSkeletonIxp,
		onPlayButtonActivated = onPlayButtonActivated,
		onPlaySquadButtonActivated = props.onPlaySquadButtonActivated,
		playButtonCaptureRef = playButtonCaptureRef,
		loadingCaptureRef = loadingCaptureRef,
		shouldLaunchWhenLoading = props.shouldLaunchWhenLoading,
		shouldLaunchOnReleaseAfterUnmount = props.shouldLaunchOnReleaseAfterUnmount,
		squadButtonMenuDirection = props.squadButtonMenuDirection,
		playableText = props.playableText,
		fiatText = props.fiatText,
		earlyAccessCaption = if FFlagEnableGameJoinEarlyAccess then props.earlyAccessCaption else nil,
		earlyAccessPending = if FFlagEnableGameJoinEarlyAccess then props.earlyAccessPending else nil,
		hidePlayableIcon = props.hidePlayableIcon,
		hideOptionalText = props.hideOptionalText,
		buttonSize = props.buttonSize,
		fillBehavior = fillBehavior,
		useUIBloxButton = props.useUIBloxButton,
		hideIfUnplayable = props.hideIfUnplayable,
		hideIfLoading = props.hideIfLoading,
		LayoutOrder = layoutOrder,
		testId = testId,
	}
end

local function PlayButtonGroupView(props)
	local tokens = props.tokens
	local buttonSize = props.buttonSize or InputSize.Medium
	local offset = 0
	if FFlagLuaAppUseTokenHeightForPlayButton then
		local key = ButtonHeightSizeKeyByInputSize[buttonSize] or "Size_1000"
		offset = if tokens and tokens.Size[key] then tokens.Size[key] else 40
	end

	local small = if tokens then tokens.Gap.Small else 8
	local width = props.width
	if props.expandWidthForSecondaryPlayButton and props.secondaryPlayButtonState ~= nil and width ~= nil then
		width = UDim.new(width.Scale * 2, width.Offset * 2 + small)
	end

	local kind = if width then FillBehavior.Fill else props.fillBehavior
	local fillBehavior
	if props.secondaryPlayButtonState ~= nil or width ~= nil then
		fillBehavior = if kind == "Fill" then FillBehavior.Fill else FillBehavior.Fit
	else
		fillBehavior = kind
	end

	local text = if props.testId then `{props.testId}--secondary` else nil

	return React.createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = if FFlagLuaAppUseTokenHeightForPlayButton then UDim2.new(
				if width then width elseif kind == "Fill" then UDim.new(1, 0) else UDim.new(0, 0),
				UDim.new(0, offset)
			)
			elseif width then UDim2.new(width, UDim.new(0, 0))
			elseif kind == "Fill" then UDim2.new(1, 0, 1, 0)
			else nil,
		AutomaticSize = if FFlagLuaAppUseTokenHeightForPlayButton
			then (if kind ~= "Fill" then Enum.AutomaticSize.X else nil)
			elseif kind == "Fill" then Enum.AutomaticSize.Y
			else Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[React.Tag] = if FFlagLuaAppMediaGalleryGamepadSupport then nil else props.tag,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = if kind == "Fill" then Enum.UIFlexAlignment.Fill else Enum.UIFlexAlignment.None,
			Padding = UDim.new(0, small),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		PlayButton = React.createElement(
			PlayButtonView,
			makePlayButtonProps(
				props,
				props.playButtonState,
				props.onPlayButtonActivated,
				props.playButtonCaptureRef,
				props.loadingCaptureRef,
				fillBehavior,
				1,
				props.testId,
				if FFlagLuaAppMediaGalleryGamepadSupport then props.tag else nil,
				if FFlagEnableGameJoinEarlyAccess then props.showEarlyAccessTooltip else nil
			)
		),
		PopForcePicker = if SharedFlags.FFlagDebugEnablePopForcePicker
			then React.createElement(require(script.Parent.PopForcePicker), { LayoutOrder = 3 })
			else nil,

		SecondaryPlayButton = if props.secondaryPlayButtonState
			then React.createElement(
				PlayButtonView,
				makePlayButtonProps(
					props,
					props.secondaryPlayButtonState,
					props.onSecondaryPlayButtonActivated or fn,
					nil,
					nil,
					fillBehavior,
					2,
					text
				)
			)
			else nil,
	})
end

return React.memo(PlayButtonGroupView)