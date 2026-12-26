local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage
local TextSize = require(parent.TextSize)
local SignalsReact = require(parent.SignalsReact)
local SduiCompat = require(parent.SduiCompat)

local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local CursorType = Foundation.Enums.CursorType
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local SharedFlags = require(parent.SharedFlags)
local FFlagFixSduiCardFocusNavScroll = SharedFlags.FFlagFixSduiCardFocusNavScroll
local FFlagLuaAppConfigureSduiCardImageScaleType = SharedFlags.FFlagLuaAppConfigureSduiCardImageScaleType
local FFlagSduiCardBackgroundClickable = SharedFlags.FFlagSduiCardBackgroundClickable

local function fn() end

local function SduiCard(props)
	local tokens = useTokens()
	local selectionImageObject = if FFlagFixSduiCardFocusNavScroll then useCursor(CursorType.RoundedRect) else nil
	local size_2500 = tokens.Size.Size_2500

	local signalState = SignalsReact.useSignalState(function(p)
		return TextSize.getTextSizeStore(p).getTextSizeOffset(p)
	end)

	local y
	if props.descriptionMaxLines and props.descriptionMaxLines > 0 then
		local bodyMedium = tokens.Typography.BodyMedium
		local sum = bodyMedium.FontSize + signalState
		y = math.ceil(props.descriptionMaxLines * sum * bodyMedium.LineHeight)
	end

	local state, setState = React.useState(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	local selection = if FFlagFixSduiCardFocusNavScroll
		then React.useMemo(function()
			return {
				Selectable = true,
				SelectionImageObject = selectionImageObject,
				SelectionOrder = props.selectionOrder,
			}
		end, { selectionImageObject, props.selectionOrder })
		else nil

	return React.createElement(View, {
		tag = "size-full-0 row auto-y stroke-default",
		backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_100,
		cornerRadius = props.cornerRadius or UDim.new(0, tokens.Radius.Medium),
		selection = selection,
		onStateChanged = if FFlagFixSduiCardFocusNavScroll then fn else nil,
		stateLayer = if FFlagFixSduiCardFocusNavScroll and (not FFlagSduiCardBackgroundClickable or props.backgroundOnActivated == nil)
			then { affordance = StateLayerAffordance.None }
			else nil,

		onActivated = if FFlagSduiCardBackgroundClickable then props.backgroundOnActivated else nil,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = props.size,
		ZIndex = props.zIndex,
		testId = props.testId,
	}, {
		ContentSection = React.createElement(View, {
			tag = "flex-between size-full-0 auto-y col gap-xsmall padding-top-large padding-bottom-large padding-left-large padding-right-small",
			Size = UDim2.new(UDim.new(1, -size_2500), props.size and props.size.Height or UDim.new(0, 0)),
			LayoutOrder = 1,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, {
			TopContent = React.createElement(
				View,
				{ tag = "col size-full-0 auto-y gap-xsmall", LayoutOrder = 1 },
				{
					Title = React.createElement(Text, {
						Text = props.titleText,
						tag = "size-full-0 auto-y text-align-x-left text-wrap text-label-large content-emphasis",
						LayoutOrder = 1,
					}),

					Subtitle = props.descriptionText and React.createElement(Text, {
						Text = props.descriptionText,
						fontStyle = tokens.Typography.BodyMedium,
						sizeConstraint = if y then { MaxSize = Vector2.new(math.huge, y) } else nil,

						tag = {
							["size-full-0 auto-y text-align-x-left text-wrap"] = true,
							["text-truncate-split"] = if y then true else false,
						},
						LayoutOrder = 2,
					}) or nil,
				}
			),

			CTAContainer = if props.ctaText and props.ctaOnActivated
				then React.createElement(
					View,
					{ tag = "auto-xy padding-top-medium", LayoutOrder = 2 },
					{
						CTAButton = React.createElement(Button, {
							text = props.ctaText,
							onActivated = props.ctaOnActivated,
							variant = props.ctaVariant or ButtonVariant.SoftEmphasis,
							size = props.ctaSize or InputSize.Small,
							testId = if props.testId then `{props.testId}--cta` else nil,
						}),
					}
				)
				else nil,
		}),

		ImageSection = if props.image
			then React.createElement(LoadableImage, {
				Image = props.image,
				Size = UDim2.new(0, size_2500, 0, state),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				ImageColor3 = props.imageStyle and props.imageStyle.Color3 or tokens.Color.Content.Emphasis.Color3,
				ImageTransparency = props.imageStyle and props.imageStyle.Transparency or 0,
				ScaleType = FFlagLuaAppConfigureSduiCardImageScaleType and props.imageScaleType or Enum.ScaleType.Crop,
				cornerRadius = props.cornerRadius or UDim.new(0, tokens.Radius.Medium),
				showFailedStateWhenLoadingFailed = false,
				useShimmerAnimationWhileLoading = true,
			})
			else nil,
	})
end

return React.memo(SduiCard)