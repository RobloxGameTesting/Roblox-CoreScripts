local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local CollectionService = game:GetService("CollectionService")

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ComboButton = UIBlox.App.Button.ComboButton
local Images = UIBlox.App.ImageSet.Images
local MenuDirection = UIBlox.App.Menu.MenuDirection

local Foundation = require(parent.Foundation)
local button = Foundation.Button
local IconButton = Foundation.IconButton
local Skeleton = Foundation.Skeleton
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius

local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local PlayButtonStates = require(script.Parent.PlayButtonStates)
local EarlyAccessPlusTooltip = require(script.Parent.EarlyAccess.EarlyAccessPlusTooltip)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppPlayButtonPrivatePT = SharedFlags.FFlagLuaAppPlayButtonPrivatePT
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagLuaAppUnifyPlayButtonAllSurfacesIxp = SharedFlags.FFlagLuaAppUnifyPlayButtonAllSurfacesIxp
local FFlagLuaAppJoinTextPlayableButton = SharedFlags.FFlagLuaAppJoinTextPlayableButton
local FFlagLuaAppIconPlayButton = SharedFlags.FFlagLuaAppIconPlayButton
local FFlagLuaAppPlayButtonLoadingSkeleton = SharedFlags.FFlagLuaAppPlayButtonLoadingSkeleton
local FFlagLuaAppUnifiedPlayButtonSquadMenuDirection = SharedFlags.FFlagLuaAppUnifiedPlayButtonSquadMenuDirection
local GetFFlagUIBloxUseFoundationButton = SharedFlags.UIBlox.GetFFlagUIBloxUseFoundationButton
local FFlagLuaAppPlayButtonOptOutFoundationButton = SharedFlags.FFlagLuaAppPlayButtonOptOutFoundationButton
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppTextOnlyPlayButton = SharedFlags.FFlagLuaAppTextOnlyPlayButton
local FFlagLuaAppIconTextPlayButton = SharedFlags.FFlagLuaAppIconTextPlayButton
local FFlagLuaAppUpdatePlayButtonText = SharedFlags.FFlagLuaAppUpdatePlayButtonText
local FFlagLuaAppUseTokenHeightForPlayButton = SharedFlags.FFlagLuaAppUseTokenHeightForPlayButton
local FFlagEnableGameJoinEarlyAccess = SharedFlags.FFlagEnableGameJoinEarlyAccess
local text = FFlagLuaAppIconPlayButton and "play-xlarge" or nil
local iconscommonplay = Images["icons/common/play"]
local iconsactionstruncationCollapse = Images["icons/actions/truncationCollapse"]
local iconsactionstruncationExpand = Images["icons/actions/truncationExpand"]

local function fn() end

local ButtonHeightSizeKeyByInputSize = require(script.Parent.ButtonHeightSizeKeyByInputSize)

local function PlayButtonView(props)
	local tokens = props.tokens
	local playButtonState = props.playButtonState
	local localized = props.localized

	local showEarlyAccessTooltip = false
	local element
	local v
	local onPlayButtonActivated = props.onPlayButtonActivated
	if FFlagEnableGameJoinEarlyAccess then
		showEarlyAccessTooltip = props.showEarlyAccessTooltip == true
		local isOpen, setIsOpen = React.useState(showEarlyAccessTooltip)
		local ref = React.useRef(nil)
		v = ref
		if showEarlyAccessTooltip then
			onPlayButtonActivated = function()
				setIsOpen(false)
				props.onPlayButtonActivated()
			end
			element = React.createElement(EarlyAccessPlusTooltip, {
				isOpen = isOpen,
				onRequestClose = function()
					setIsOpen(false)
				end,
				anchorRef = ref,
			})
		end
	end

	local callback
	if FFlagLuaAppMediaGalleryGamepadSupport then
		local tag = props.tag
		local playButtonCaptureRef = props.playButtonCaptureRef
		local ref = React.useRef(nil)
		callback = React.useCallback(function(current)
			local refCurrent = ref.current
			if refCurrent ~= nil and refCurrent ~= current and tag ~= nil then
				CollectionService:RemoveTag(refCurrent, tag)
			end
			ref.current = current
			if tag ~= nil and current ~= nil then
				CollectionService:AddTag(current, tag)
			end
			if type(playButtonCaptureRef) == "function" then
				playButtonCaptureRef(current)
			elseif playButtonCaptureRef ~= nil then
				playButtonCaptureRef.current = current
			end
		end, { tag, playButtonCaptureRef })
	end

	local flag = false
	local isDisabled = false
	local isDisabled2 = false
	local buttonSize = props.buttonSize or InputSize.Medium
	local v2
	if FFlagLuaAppUseTokenHeightForPlayButton then
		local key = ButtonHeightSizeKeyByInputSize[buttonSize] or "Size_1000"
		v2 = if tokens and tokens.Size[key] then tokens.Size[key] else 40
	end

	local fillBehavior = if props.width then FillBehavior.Fill else props.fillBehavior
	local variant, icon, text2
	local element2
	local udim

	local earlyAccessPending = FFlagEnableGameJoinEarlyAccess
		and playButtonState == PlayButtonStates.EarlyAccessLocked
		and props.earlyAccessPending == true

	if playButtonState == PlayButtonStates.Loading then
		if props.hideIfLoading then
			return nil
		end

		local v3 = FFlagLuaAppPlayButtonLoadingSkeleton
			and not props.useUIBloxButton
			and (not FFlagLuaAppUnifyPlayButtonAllSurfacesIxp or props.hasPlayButtonLoadingSkeletonIxp)

		if v3 then
			local offset

			if FFlagLuaAppUseTokenHeightForPlayButton then
				offset = v2
			else
				local key = ButtonHeightSizeKeyByInputSize[buttonSize] or "Size_1000"
				offset = tokens and tokens.Size[key]
			end
			udim = if fillBehavior == "Fill" then UDim.new(1, 0) else UDim.new(0, offset)

			local udim_2 = UDim2.new(udim, UDim.new(0, offset))

			local v4 = FFlagLuaAppUnifyPlayButtonAllSurfacesIxp
				or props.shouldLaunchWhenLoading
				or props.shouldLaunchOnReleaseAfterUnmount

			local skeleton = React.createElement(Skeleton, {
				Size = if v4 then UDim2.fromScale(1, 1) else udim_2,
				radius = Radius.Medium,
				ZIndex = 2,
			})

			if v4 then
				element2 = React.createElement("TextButton", {
					Size = udim_2,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 2,
					ref = props.loadingCaptureRef,
					[React.Event.Activated] = props.onPlayButtonActivated,
				}, { Skeleton = skeleton })
			else
				element2 = skeleton
			end

			isDisabled2 = true
		end

		variant = ButtonVariant.Emphasis
	elseif playButtonState == PlayButtonStates.Playable then
		variant = ButtonVariant.Emphasis

		local v3 = FFlagLuaAppIconTextPlayButton
			or FFlagLuaAppTextOnlyPlayButton
			or FFlagLuaAppJoinTextPlayableButton
				and (not FFlagLuaAppUnifyPlayButtonAllSurfacesIxp or props.hasJoinTextPlayableButtonIxp)

		if v3 then
			text2 = props.playableText or (if FFlagLuaAppUpdatePlayButtonText then localized.play else localized.join)

			if FFlagLuaAppIconTextPlayButton and not props.hidePlayableIcon then
				icon = text
			end
		else
			if not FFlagLuaAppIconPlayButton and not props.hidePlayableIcon then
				icon = "icons/common/play"
			end
			text2 = props.playableText

			if FFlagLuaAppIconPlayButton and not props.hidePlayableIcon then
				icon = text2 and text2 ~= "" and "icons/common/play" or text
			end
		end
	elseif GetFFlagIsSquadEnabled() and playButtonState == PlayButtonStates.PlayableWithParty then
		icon = iconscommonplay
		text2 = if props.hideOptionalText then nil else localized.joinWithParty
		flag = true
	elseif GetFFlagIsSquadEnabled() and playButtonState == PlayButtonStates.WaitingForParty then
		icon = iconscommonplay
		text2 = if props.hideOptionalText then nil else localized.waitingForParty
		isDisabled2 = true
		isDisabled = true
		flag = true
	elseif playButtonState == PlayButtonStates.PaidAccess then
		local price = props.gameProductInfo and props.gameProductInfo.price or 0
		text2 = tostring(price)
		variant = ButtonVariant.Emphasis
		icon = "icons/common/robux"
	elseif playButtonState == PlayButtonStates.FiatPaidAccess then
		variant = ButtonVariant.Emphasis
		local localizedFiatPrice = props.gameProductInfo and props.gameProductInfo.localizedFiatPrice or ""
		text2 = props.fiatText or localizedFiatPrice
	elseif playButtonState == PlayButtonStates.DemoMode then
		variant = ButtonVariant.SubEmphasis
		text2 = localized.playDemo
	elseif FFlagLuaAppPlayButtonPrivatePT and playButtonState == PlayButtonStates.Playtest then
		variant = ButtonVariant.SubEmphasis
		text2 = localized.playtest
	elseif playButtonState == PlayButtonStates.ActionNeeded then
		variant = ButtonVariant.Emphasis
		text2 = localized.unlock
	elseif playButtonState == PlayButtonStates.UnplayableOther then
		if props.hideIfUnplayable then
			return nil
		end
		variant = ButtonVariant.Subtle
		icon = "icons/status/unavailable"
		text2 = if props.hideOptionalText then nil else localized.unavailable
		isDisabled2 = true
	elseif FFlagEnableGameJoinEarlyAccess and playButtonState == PlayButtonStates.EarlyAccessLocked then
		variant = ButtonVariant.Subtle
		text2 = if earlyAccessPending then nil else props.earlyAccessCaption or localized.earlyAccess
		isDisabled2 = true
	else
		error("invalid play button state!")
	end

	local playButton

	if flag then
		if not FFlagLuaAppUseTokenHeightForPlayButton then
			local key = ButtonHeightSizeKeyByInputSize[buttonSize] or "Size_1000"
			v2 = if tokens and tokens.Size[key] then tokens.Size[key] else 40
		end

		playButton = React.createElement(ComboButton, {
			size = UDim2.new(1, 0, 0, v2),
			button = {
				icon = icon,
				text = text2,
				isDisabled = isDisabled2,
				onActivated = if not isDisabled2 then onPlayButtonActivated else function() end,
			},
			overflow = {
				icon = if FFlagLuaAppUnifiedPlayButtonSquadMenuDirection and props.squadButtonMenuDirection == MenuDirection.Down
					then iconsactionstruncationExpand
					else iconsactionstruncationCollapse,

				isDisabled = isDisabled,
				onActivated = if not isDisabled then props.onPlaySquadButtonActivated else function() end,
			},
			testId = props.testId,
		})
	elseif props.useUIBloxButton then
		if not FFlagLuaAppUseTokenHeightForPlayButton then
			local key = ButtonHeightSizeKeyByInputSize[buttonSize] or "Size_1000"
			v2 = if tokens and tokens.Size[key] then tokens.Size[key] else 40
		end
		local isFit = fillBehavior == "Fit"
		local udim_2 = if isFit then UDim2.new(0, 0, 0, v2) else UDim2.new(1, 0, 0, v2)

		local isLoading = playButtonState == PlayButtonStates.Loading
		local buttonType
		if variant == ButtonVariant.SubEmphasis then
			buttonType = ButtonType.PrimarySystem
		elseif variant == ButtonVariant.Subtle then
			buttonType = ButtonType.Secondary
		else
			buttonType = ButtonType.PrimaryContextual
		end
		local icon2 = if icon == text then iconscommonplay else icon

		if type(icon2) == "string" then
			icon2 = Images[icon2]
		end

		playButton = React.createElement(Button, {
			size = udim_2,
			fitContent = isFit,
			buttonType = buttonType,
			icon = icon2,
			text = text2,
			isLoading = isLoading or earlyAccessPending,
			isDisabled = isDisabled2 or isLoading,
			userInteractionEnabled = not (isDisabled2 or isLoading),
			onActivated = if not isDisabled2 and not isLoading then onPlayButtonActivated else fn,
			ref = if FFlagLuaAppMediaGalleryGamepadSupport then callback else props.playButtonCaptureRef,
			[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
			DO_NOT_USE_useUIBloxButton =
				if GetFFlagUIBloxUseFoundationButton() or FFlagLuaAppPlayButtonOptOutFoundationButton then true else nil,
		})

		if
			(
				FFlagLuaAppUnifyPlayButtonAllSurfacesIxp
				or props.shouldLaunchWhenLoading
				or props.shouldLaunchOnReleaseAfterUnmount
			)
			and isLoading
		then
			element2 = React.createElement("TextButton", {
				Size = udim_2,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
				ref = props.loadingCaptureRef,
				[React.Event.Activated] = props.onPlayButtonActivated,
			})
		end
	else
		local v3 = if FFlagLuaAppIconPlayButton then (text2 == nil or text2 == "") and icon ~= nil else nil

		if
			FFlagLuaAppIconPlayButton
			and (not FFlagLuaAppUnifyPlayButtonAllSurfacesIxp or props.hasIconPlayButtonIxp)
			and v3
		then
			playButton = React.createElement(IconButton, {
				icon = icon,
				variant = variant,
				size = buttonSize,
				width = if FFlagLuaAppPlayButtonLoadingSkeleton and playButtonState == PlayButtonStates.Loading
					then udim
					else nil,

				fillBehavior = fillBehavior,
				isDisabled = isDisabled2,
				onActivated = if not isDisabled2 then onPlayButtonActivated else fn,
				ref = if FFlagLuaAppMediaGalleryGamepadSupport then callback else props.playButtonCaptureRef,
				testId = props.testId,
			})
		else
			playButton = React.createElement(button, {
				icon = icon,
				text = text2,
				variant = variant,
				size = buttonSize,
				width = if FFlagLuaAppPlayButtonLoadingSkeleton and playButtonState == PlayButtonStates.Loading
					then udim
					else nil,

				fillBehavior = fillBehavior,
				isLoading = if earlyAccessPending then true else nil,
				isDisabled = isDisabled2,
				onActivated = if not isDisabled2 then onPlayButtonActivated else fn,
				ref = if FFlagLuaAppMediaGalleryGamepadSupport then callback else props.playButtonCaptureRef,
				testId = props.testId,
			})
		end
	end

	return React.createElement("Frame", {
		ref = if FFlagEnableGameJoinEarlyAccess and showEarlyAccessTooltip then v else nil,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = if FFlagLuaAppUseTokenHeightForPlayButton then UDim2.new(
				if props.width then props.width elseif fillBehavior == "Fill" then UDim.new(1, 0) else UDim.new(0, 0),
				UDim.new(0, v2)
			)
			elseif props.width
			then UDim2.new(props.width, UDim.new(0, 0))
			elseif fillBehavior == "Fill" then UDim2.new(1, 0, 1, 0)
			else nil,
		AutomaticSize = if FFlagLuaAppUseTokenHeightForPlayButton
			then (if fillBehavior ~= "Fill" then Enum.AutomaticSize.X else nil)
			elseif fillBehavior == "Fill" then Enum.AutomaticSize.Y
			else Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[React.Tag] = if FFlagLuaAppMediaGalleryGamepadSupport then nil else props.tag,
	}, {
		LoadingSkeleton = if playButtonState == PlayButtonStates.Loading then element2 else nil,
		PlayButton = playButton,
		EarlyAccessTooltip = if FFlagEnableGameJoinEarlyAccess then element else nil,
	})
end

return React.memo(PlayButtonView)