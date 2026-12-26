local ContentProvider = game:GetService("ContentProvider")
local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local UIBlox = require(parent.UIBlox)
local Cryo = require(parent.Cryo)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local TextSize = require(parent.TextSize)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SignalsReact = require(parent.SignalsReact)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local HoldDetector = require(parent.HoldToPlay).HoldDetector
local SduiDefaultTileImage = require(script.Parent.SduiDefaultTileImage)
local useTileHoldAction = require(script.Parent.useTileHoldAction)

local FFlagSduiTileDisableLegacyHover = require(ServerDrivenUi.Flags).FFlagSduiTileDisableLegacyHover
local FFlagSduiGameTileEnableHoverInVR = require(parent.SharedFlags).FFlagSduiGameTileEnableHoverInVR

local FFlagLuaAppHomePageFirstImageLoadObserver = require(parent.SharedFlags).FFlagLuaAppHomePageFirstImageLoadObserver
local FFlagSduiPreloadImageClientHint = require(parent.SharedFlags).FFlagSduiPreloadImageClientHint
local FFlagSduiTileThumbnailPadding = require(parent.SharedFlags).FFlagSduiTileThumbnailPadding
local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback

local FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay = require(parent.SharedFlags).FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay

local SduiTileInsetImage = require(script.Parent.SduiTileInsetImage)

local v = {}

local fn = if FFlagSduiPreloadImageClientHint
	then require(parent.SduiSharedUtilities).isRobloxContentUrl
	else function(text: string): boolean
		return string.match(text, "^rbxthumb://") ~= nil or string.match(text, "^rbxasset") ~= nil
	end

local function maybeLayoutForButton(p, rightContent, small: number, offset: number, flag: boolean?)
	if rightContent == nil or flag then
		return p
	end

	return {
		Content = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				HorizontalFlex = Enum.UIFlexAlignment.None,
				SortOrder = Enum.SortOrder.Name,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, small or 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			}),
			UIPadding = if offset > 0
				then React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, offset),
					PaddingRight = UDim.new(0, offset),
					PaddingBottom = UDim.new(0, offset),
				})
				else nil,

			LeftContent = React.createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(0, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
				},
				Cryo.Dictionary.join({
					UIFlexItem = React.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.Shrink,
					}),
				}, p)
			),
			RightContent = rightContent,
		}),
	}
end

local function DirectionalFocusThumbnailOverlay(props)
	local signalState = SignalsReact.useSignalState(GetInputModeStore(false).getLastInputType)
	if signalState ~= Responsive.Input.Directional then
		return nil
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, {
		Content = React.createElement(getSduiComponentWrapper(props.componentConfig), {
			componentConfig = props.componentConfig,
			debugName = "SduiTile.FocusThumbnailOverlay",
			sduiContext = props.sduiContext,
		}),
	})
end

local function SduiTile(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local zIndex = props.zIndex
	local position = props.position
	local backgroundColor3 = props.backgroundColor3
	local selectionOrder = props.selectionOrder

	React.useLayoutEffect(function()
		local image = props.image
		if image and fn(image) then
			task.spawn(function()
				ContentProvider:PreloadAsync({ image })
			end)
		end
	end, { props.image })

	local textSizeOffset = TextSize.getTextSizeStore(false).getTextSizeOffset(false)

	local tokens = useTokens()

	local imageAspectRatio
	if props.imageAspectRatio and props.imageAspectRatio == 0 then
		imageAspectRatio = 1
	else
		imageAspectRatio = props.imageAspectRatio or 1
	end

	local titleLines = props.titleLines or 1
	local cornerRadius = props.cornerRadius or tokens.Radius.Medium

	local titleFont = props.titleFont or tokens.Typography.TitleMedium
	local emphasis = tokens.Color.Content.Emphasis
	local yOffset = math.ceil(titleLines * (titleFont.LineHeight * titleFont.FontSize + textSizeOffset))

	local hasCtaButtonComponent = props.ctaButtonComponent ~= nil

	local state, setState = React.useState(false)

	local isContained = props.isContained
	local v2, backgroundColor

	if props.backgroundStyle ~= nil then
		v2 = props.backgroundStyle

		backgroundColor = v2.Color3
	else
		v2 = tokens.Color.Surface.Surface_100
		backgroundColor = backgroundColor3 or v2.Color3
	end

	local containmentPadding = props.containmentPadding or tokens.Padding.Small

	local state2, setState2 = React.useState(false)

	local v3 = if props.isHovered ~= nil then props.isHovered else state2

	local callback = React.useCallback(function()
		local inputType
		if FFlagSduiGameTileEnableHoverInVR then
			inputType = GetInputModeStore(false).getPreferredInputType(false)
		else
			inputType = GetInputModeStore(false).getLastInputType(false)
		end

		if inputType == Responsive.Input.Pointer then
			setState2(true)
			if props.onMouseEnter then
				props.onMouseEnter()
			elseif props.setCustomConditionState then
				props.setCustomConditionState("hovered", true)
			end
		end
	end, { props.onMouseEnter, props.setCustomConditionState })

	local callback2 = React.useCallback(function()
		setState2(false)
		if props.onMouseLeave then
			props.onMouseLeave()
		elseif props.setCustomConditionState then
			props.setCustomConditionState("hovered", false)
		end
	end, { props.onMouseLeave, props.setCustomConditionState })

	local v4
	local setState3
	local v5
	if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay then
		v4, setState3 = React.useState(false)
		v5 = props.isSelected == nil
		if props.isSelected ~= nil then
			v4 = props.isSelected
		end
	end

	local callback3 = React.useCallback(
		function()
			if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay and setState3 and v5 then
				setState3(true)
			end
			if props.onSelectionGained then
				props.onSelectionGained()
			elseif props.setCustomConditionState then
				props.setCustomConditionState("selected", true)
			end
		end,
		{
			props.onSelectionGained,
			props.setCustomConditionState,
			if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay then setState3 else nil,
			if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay then v5 else nil,
		}
	)

	local callback4 = React.useCallback(
		function()
			if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay and setState3 then
				setState3(false)
			end
			if props.onSelectionLost then
				props.onSelectionLost()
			elseif props.setCustomConditionState then
				props.setCustomConditionState("selected", false)
			end
		end,
		{
			props.onSelectionLost,
			props.setCustomConditionState,
			if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay then setState3 else nil,
		}
	)

	local tileHoldAction = useTileHoldAction(props.holdActionConfig, props.setGuiObject, props.onActivated)

	local callback5
	local callback6
	local callback7
	if FFlagLuaAppSduiGameTileFeedback then
		local ref = React.useRef(false)

		callback5 = React.useCallback(function(...)
			ref.current = false

			if props.onGuiStateChanged then
				props.onGuiStateChanged(...)
			end
		end, { props.onGuiStateChanged })

		callback7 = React.useCallback(function()
			if ref.current then
				ref.current = false
				return
			end

			if tileHoldAction then
				tileHoldAction.onActivated()
			elseif props.onActivated then
				props.onActivated()
			end
		end, { tileHoldAction, props.onActivated })

		callback6 = React.useCallback(function()
			if props.onTouchLongPress and not props.isDisabled then
				local current = ref.current
				ref.current = true
				if not current then
					props.onTouchLongPress()
				end
			end
		end, { props.onTouchLongPress, props.isDisabled })
	end

	local v6
	local propsContainmentPadding
	local udim
	local udim_2
	if not FFlagSduiTileDisableLegacyHover and props.enableLegacyHoverState then
		v6 = v3
		propsContainmentPadding = props.containmentPadding or tokens.Padding.Medium
		udim = if v3 then UDim2.new(1, propsContainmentPadding * 2, 1, propsContainmentPadding * 2) else nil
		udim_2 = if v3 then UDim2.new(0, -propsContainmentPadding, 0, -propsContainmentPadding) else nil
	end

	local transparency = v2.Transparency

	local element
	if props.imagePadding ~= nil then
		element = React.createElement(SduiTileInsetImage, {
			image = props.image,
			imageComponent = props.imageComponent,
			imagePadding = props.imagePadding,
			imageCornerRadius = props.imageCornerRadius or 1000,
			cardCornerRadius = cornerRadius,
			isContained = isContained,
			backgroundStyle = props.thumbnailBackgroundStyle,
		})
	end

	return React.createElement("TextButton", {
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
		ref = if tileHoldAction then tileHoldAction.tileRef else props.setGuiObject,
		Size = udim or size or UDim2.new(1, 0, 1, 0),
		Position = udim_2 or position,
		AnchorPoint = anchorPoint,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		SelectionImageObject = props.sduiContext.dependencies.cursors.tileCursor,
		Active = if FFlagLuaAppSduiGameTileFeedback then not props.isDisabled else props.isDisabled,
		Selectable = if FFlagLuaAppSduiGameTileFeedback then props.selectable else nil,
		[React.Change.GuiState] = if FFlagLuaAppSduiGameTileFeedback then callback5 else props.onGuiStateChanged,
		[React.Event.Activated] = if FFlagLuaAppSduiGameTileFeedback then callback7
			elseif tileHoldAction then tileHoldAction.onActivated
			else props.onActivated,
		[React.Event.MouseEnter] = callback,
		[React.Event.MouseLeave] = callback2,
		[React.Event.SelectionGained] = callback3,
		[React.Event.SelectionLost] = callback4,
		[React.Event.TouchLongPress] =
			if FFlagLuaAppSduiGameTileFeedback and props.onTouchLongPress then callback6 else nil,

		ClipsDescendants = false,
		Text = "",
		TextTransparency = 1,
		BackgroundTransparency = if isContained or v6 then transparency else 1,
		AutoButtonColor = false,
		AutomaticSize = automaticSize or Enum.AutomaticSize.Y,
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
		SelectionOrder = selectionOrder,
	}, {
		UIPadding = if FFlagSduiTileDisableLegacyHover then nil
			elseif v6 then React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, propsContainmentPadding),
				PaddingRight = UDim.new(0, propsContainmentPadding),
				PaddingTop = UDim.new(0, propsContainmentPadding),
			})
			else nil,

		UICorner = if isContained or not FFlagSduiTileDisableLegacyHover and v6
			then React.createElement("UICorner", { CornerRadius = UDim.new(0, cornerRadius) })
			else nil,

		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Gap.Medium),
			HorizontalAlignment = if FFlagSduiTileThumbnailPadding then Enum.HorizontalAlignment.Center else nil,
		}),
		ImageFrame = React.createElement("Frame", {
			[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver and "observed-image" or nil,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = if FFlagSduiTileThumbnailPadding and props.thumbnailPadding ~= nil
				then UDim2.new(1, props.thumbnailPadding * -2, 1 / imageAspectRatio, 0)
				else UDim2.new(1, 0, 1 / imageAspectRatio, 0),
			ZIndex = -1,
			LayoutOrder = 1,
			ClipsDescendants = if isContained then true else nil,
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
		}, {
			BackgroundImage = if props.backgroundImageComponent
				then props.backgroundImageComponent
				elseif props.backgroundImage then React.createElement(ImageSetLabel, {
					Size = UDim2.new(1, 0, 1, 0),
					Image = props.backgroundImage,
					BackgroundTransparency = 1,
					ZIndex = -3,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, cornerRadius),
					}),
				})
				else nil,

			Thumbnail = if element then element
				elseif props.imageComponent then props.imageComponent
				elseif props.image then React.createElement(SduiDefaultTileImage, {
					image = props.image,
					thumbnailBackgroundStyle = props.thumbnailBackgroundStyle,
					isContained = isContained,
					cardCornerRadius = cornerRadius,
				})
				else nil,

			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = imageAspectRatio or 1,
			}),
			ThumbnailOverlay = props.thumbnailOverlayComponent,
			OverflowMenu = if FFlagLuaAppSduiGameTileFeedback then props.thumbnailOverflowMenuComponent else nil,

			HoverOverlay = if v3 and not state
				then React.createElement("Frame", {
					BackgroundColor3 = tokens.Color.State.Hover.Color3,
					BackgroundTransparency = tokens.Color.State.Hover.Transparency,
					Size = UDim2.new(1, 0, 1, if isContained then cornerRadius else 0),
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, cornerRadius),
					}),
				})
				else nil,

			HoverThumbnailOverlay = if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay and v3 and not props.isDisabled and props.hoverThumbnailOverlayComponent
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
				}, {
					Content = React.createElement(getSduiComponentWrapper(props.hoverThumbnailOverlayComponent), {
						componentConfig = props.hoverThumbnailOverlayComponent,
						debugName = "SduiTile.HoverThumbnailOverlay",
						sduiContext = props.sduiContext,
					}),
				})
				else nil,

			FocusThumbnailOverlay = if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay and v4 and not v3 and not props.isDisabled and props.focusThumbnailOverlayComponent
				then React.createElement(DirectionalFocusThumbnailOverlay, {
					componentConfig = props.focusThumbnailOverlayComponent,
					sduiContext = props.sduiContext,
				})
				else nil,
		}),

		BottomContent = React.createElement(
			"Frame",
			{
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 2,
				ZIndex = 1,
			},
			maybeLayoutForButton(
				{
					UIPadding = if isContained and not hasCtaButtonComponent
						then React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, containmentPadding),
							PaddingRight = UDim.new(0, containmentPadding),
							PaddingBottom = UDim.new(0, containmentPadding),
						})
						else nil,

					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.Name,
						HorizontalFlex = Enum.UIFlexAlignment.Fill,
					}),

					["1_Title"] = if props.titleComponent
						then props.titleComponent
						elseif props.titleText and props.titleText ~= ""
						then React.createElement("TextLabel", {
							Size = UDim2.new(1, 0, 0, yOffset),
							BackgroundTransparency = 1,
							Text = props.titleText,
							FontFace = normalizeFontFace(titleFont.Font),
							TextSize = titleFont.FontSize,
							TextTransparency = emphasis.Transparency,
							TextColor3 = emphasis.Color3,
							TextWrapped = titleLines > 1,
							TextTruncate = Enum.TextTruncate.SplitWord,
							TextXAlignment = props.titleTextXAlignment or Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							AutomaticSize = hasCtaButtonComponent and Enum.AutomaticSize.X or nil,
						})
						else nil,

					["2_Footer"] = if props.footerComponent then props.footerComponent else nil,

					["3_BottomButton"] = if props.bottomButtonComponent
						then React.createElement("Frame", {
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 0, 0),
							[React.Event.MouseEnter] = function()
								if setState then
									setState(true)
								end
							end,
							[React.Event.MouseLeave] = function()
								if setState then
									setState(false)
								end
							end,
						}, {
							UIPadding = React.createElement("UIPadding", {
								PaddingTop = UDim.new(0, props.bottomButtonGap or tokens.Gap.Small),
							}),
							Content = props.bottomButtonComponent,
						})
						else nil,

					Z_3_ExtraOverflow = if FFlagSduiTileDisableLegacyHover then nil
						elseif v6 and props.renderLegacyHoverState then React.createElement(
							"Frame",
							{
								Size = UDim2.new(1, 0, 0, 0),
								ZIndex = -1,
							},
							{
								ExtraOverflow = props.renderLegacyHoverState(
									propsContainmentPadding,
									backgroundColor,
									cornerRadius
								),
							}
						)
						else nil,
				},
				props.ctaButtonComponent,
				tokens.Gap.Small,
				if isContained then containmentPadding else 0,
				v6
			)
		),
		ExtraChildren = if props.focusNavActionsComponent or props.children
			then React.createElement(
				React.Fragment,
				nil,
				Cryo.Dictionary.join(props.children or v, {
					focusNavActions = props.focusNavActionsComponent,
				})
			)
			else nil,

		HoldDetector = if tileHoldAction and tileHoldAction.holdDetectorProps
			then React.createElement(HoldDetector, tileHoldAction.holdDetectorProps)
			else nil,
	})
end

return React.memo(SduiTile)