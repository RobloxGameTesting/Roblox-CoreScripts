local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LocalizationService = game:GetService("LocalizationService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Roact = require(parent3.Roact)
local React = require(parent3.React)

local UIBlox = require(parent3.UIBlox)
local Foundation = require(parent3.Foundation)
local Skeleton = Foundation.Skeleton
local useTokens = Foundation.Hooks.useTokens

local useStyleMetadata = UIBlox.Core.Style.useStyleMetadata
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Core.Style.withStyle
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local useCursor = UIBlox.App.SelectionCursor.useCursor

local RoactGamepad = require(parent3.RoactGamepad)

local RoactFitComponents = require(parent3.RoactFitComponents)
local FitFrameHorizontal = RoactFitComponents.FitFrameHorizontal
local FitTextLabel = RoactFitComponents.FitTextLabel

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)
local FFlagBuyRobuxPageFitToViewport = require(parent2.Flags.FFlagBuyRobuxPageFitToViewport)
local formatNumber = require(parent2.Utility.formatNumber)

local iconscommonrobux = Images["icons/common/robux"]

local vector2 = Vector2.new(397, 440)

local dict = {}
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function renderWithProviders(props, p, p2, selectionImageObject, _, tokens, ref)
	local fitToViewport = FFlagBuyRobuxPageFitToViewport and props.fitToViewport
	if props.robuxAmount == nil then
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size =
				if fitToViewport then UDim2.fromScale(0, 0.9) else UDim2.new(0, props.scale * 404, 0, props.scale * 448),
			LayoutOrder = if fitToViewport then props.layoutOrder else nil,
		}, {
			AspectRatio = if fitToViewport
				then Roact.createElement("UIAspectRatioConstraint", {
					AspectRatio = 101 / 112,
					AspectType = Enum.AspectType.ScaleWithParentSize,
					DominantAxis = Enum.DominantAxis.Height,
				})
				else nil,

			SizeConstraint = fitToViewport and Roact.createElement("UISizeConstraint", {
				MaxSize = vector2,
			}),
			ShimmerPanel = Roact.createElement(Skeleton, { Size = UDim2.new(1, 0, 1, 0) }),
		})
	end
	local theme = p2.Theme
	local font = p2.Font

	local textSize = props.scale * 64
	local formattedNumber = formatNumber(LocalizationService.RobloxLocaleId, props.robuxAmount)

	local v = 0
	if fitToViewport then
		local text = `{formattedNumber}|{textSize}`
		v = dict[text]
		if v == nil then
			local textServiceTextSize = TextService:GetTextSize(
				formattedNumber,
				textSize,
				font.Title.Font,
				Vector2.new(10000, 10000)
			)
			v = textServiceTextSize.X
			dict[text] = v
		end
	end

	local color3 = tokens.Color.Surface.Surface_100.Color3

	if props.selected then
		color3 = color3:Lerp(tokens.Color.Surface.Surface_200.Color3, 0.5)
	end

	return Roact.createElement(RoactGamepad.Focusable[ImageSetButton], {
		LayoutOrder = props.layoutOrder,
		BackgroundColor3 = theme.UIEmphasis.Color,
		BackgroundTransparency = theme.UIEmphasis.Transparency,
		Size = if fitToViewport then UDim2.fromScale(0, 0.9) else UDim2.new(0, props.scale * 404, 0, props.scale * 448),

		Image = nil,

		SelectionImageObject = selectionImageObject,
		[Roact.Ref] = props.forwardRef,

		NextSelectionUp = nil,
		NextSelectionDown = nil,
		NextSelectionLeft = props.nextSelectionLeft,
		NextSelectionRight = props.nextSelectionRight,
		inputBindings = {
			Activated = if props.onActivated ~= nil
				then RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, function()
					props.onActivated(props.packageId)
				end)
				else nil,
		},

		[Roact.Event.Activated] = function()
			props.onActivated(props.packageId)
		end,
		[Roact.Event.MouseMoved] = function()
			props.onHover(props.forwardRef, true)
		end,
		[Roact.Event.MouseEnter] = function()
			props.onHover(props.forwardRef, true)
		end,
		[Roact.Event.MouseLeave] = function()
			props.onHover(props.forwardRef, false)
		end,
		[Roact.Event.SelectionGained] = function()
			props.onSelect(props.forwardRef)
		end,
	}, {
		AspectRatio = if fitToViewport
			then Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = 101 / 112,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Height,
			})
			else nil,

		SizeConstraint = fitToViewport and Roact.createElement("UISizeConstraint", {
			MaxSize = vector2,
		}),
		Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Outline = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = color3,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -3, 1, -3),
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			MiddleContent = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = if fitToViewport then UDim.new(0.05, 0) else UDim.new(0, props.scale * 24),
					PaddingBottom = if fitToViewport then UDim.new(0.05, 0) else nil,
				}),
				Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, if fitToViewport then 10 else props.scale * 17.5),
				}),
				RobuxImageFrame = Roact.createElement("Frame", {
					LayoutOrder = 1,
					Size = if fitToViewport
						then UDim2.fromScale(1, 0.5)
						else UDim2.fromOffset(props.scale * 192, props.scale * 192),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
				}, {
					AspectRatio = fitToViewport and Roact.createElement("UIAspectRatioConstraint", {
						AspectRatio = 1,
						AspectType = Enum.AspectType.FitWithinMaxSize,
						DominantAxis = Enum.DominantAxis.Width,
					}),

					FlexItem = fitToViewport and Roact.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.Fill,
					}),
					RobuxImage = Roact.createElement(ImageSetLabel, {
						Size = if fitToViewport then UDim2.fromScale(1, 1)
							elseif props.selected then UDim2.fromOffset(
								props.scale * 192 * 1.6,
								props.scale * 192 * 1.6
							)
							else UDim2.fromOffset(props.scale * 192, props.scale * 192),
						[Roact.Ref] = if fitToViewport then ref else nil,
						Position = if props.selected and not fitToViewport
							then UDim2.new(0.5, 0, 0.3, 0)
							else UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),

						BackgroundTransparency = 1,
						Image = props.robuxImage,
						ImageTransparency = 0,
					}),
				}),
				RobuxAmount = Roact.createElement(
					fitToViewport and "Frame" or FitFrameHorizontal,
					{
						LayoutOrder = 2,
						AnchorPoint = Vector2.new(0.5, 0.5),

						height = if fitToViewport then nil else UDim.new(0, textSize),
						Size = if fitToViewport then UDim2.fromScale(1, 0.18) else nil,
						contentPadding = if fitToViewport then nil else UDim.new(0, 0),

						FillDirection = if fitToViewport then nil else Enum.FillDirection.Horizontal,
						VerticalAlignment = if fitToViewport then nil else Enum.VerticalAlignment.Center,
						BackgroundTransparency = 1,
					},
					{
						SizeConstraint = fitToViewport and Roact.createElement("UISizeConstraint", {
							MinSize = Vector2.new(0, 40),
							MaxSize = Vector2.new(math.huge, 64),
						}),
						Layout = fitToViewport and Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						Icon = Roact.createElement(
							ImageSetLabel,
							{
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								Size =
									if fitToViewport then UDim2.fromScale(0, 1) else UDim2.new(0, textSize, 0, textSize),
								Image = iconscommonrobux,
								ImageColor3 = theme.TextEmphasis.Color,
								ImageTransparency = theme.TextEmphasis.Transparency,
							},
							if fitToViewport then {
								AspectRatio = Roact.createElement("UIAspectRatioConstraint", {
									AspectRatio = 1,
									AspectType = Enum.AspectType.ScaleWithParentSize,
									DominantAxis = Enum.DominantAxis.Height,
								}),
							} else nil
						),

						RobuxAmountText = Roact.createElement(fitToViewport and "TextLabel" or FitTextLabel, {
							LayoutOrder = 2,

							width = if fitToViewport then nil else FitTextLabel.Width.FitToText,
							Size = if fitToViewport then UDim2.fromScale(0, 1) else nil,
							TextScaled = if fitToViewport then true else nil,

							Text = if fitToViewport then string.gsub(formattedNumber, " ", " ") else formattedNumber,

							Font = font.Title.Font,
							TextColor3 = theme.TextEmphasis.Color,
							TextTransparency = theme.TextEmphasis.Transparency,
							TextSize = textSize,
							BackgroundTransparency = 1,
						}, {
							AspectRatio = fitToViewport and Roact.createElement("UIAspectRatioConstraint", {
								AspectRatio = v * 1.04 / textSize,
								AspectType = Enum.AspectType.ScaleWithParentSize,
								DominantAxis = Enum.DominantAxis.Height,
							}),
						}),
					}
				),
				CurrencyAmmountText = Roact.createElement(fitToViewport and "TextLabel" or FitTextLabel, {
					LayoutOrder = 3,
					AnchorPoint = Vector2.new(0.5, 0.5),

					width = if fitToViewport then nil else FitTextLabel.Width.FitToText,
					Size = if fitToViewport then UDim2.fromScale(1, 0.18) else nil,
					TextScaled = if fitToViewport then true else nil,
					TextWrapped = if fitToViewport then true else nil,

					Text = props.currencyAmountStr,

					Font = font.Header1.Font,
					TextColor3 = theme.TextEmphasis.Color,
					TextTransparency = theme.TextEmphasis.Transparency,
					TextSize = props.scale * 32,
					BackgroundTransparency = 1,
				}, {
					SizeConstraint = fitToViewport and Roact.createElement("UISizeConstraint", {
						MinSize = Vector2.new(0, 40),
						MaxSize = Vector2.new(math.huge, 64),
					}),

					Padding = fitToViewport and Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0.25, 0),
						PaddingBottom = UDim.new(0.25, 0),
					}),
				}),

				MoreText = (fitToViewport or props.robuxMoreAmount)
					and Roact.createElement(fitToViewport and "TextLabel" or FitTextLabel, {
						LayoutOrder = 4,
						AnchorPoint = Vector2.new(0.5, 0.5),

						width = if fitToViewport then nil else FitTextLabel.Width.FitToText,
						Size = if fitToViewport then UDim2.fromScale(1, 0.09) else nil,
						TextScaled = if fitToViewport then true else nil,
						TextWrapped = if fitToViewport then true else nil,

						Text = fitToViewport and props.robuxMoreAmount == nil and "" or p.moreRobux,

						Font = font.Header2.Font,
						TextColor3 = theme.TextEmphasis.Color,
						TextTransparency = theme.TextEmphasis.Transparency,
						TextSize = props.scale * 32,
						BackgroundTransparency = 1,
					}, {
						SizeConstraint = fitToViewport and Roact.createElement("UISizeConstraint", {
							MinSize = Vector2.new(0, 22),
							MaxSize = Vector2.new(math.huge, 40),
						}),
						Padding = fitToViewport and Roact.createElement("UIPadding", {
							PaddingTop = UDim.new(0.1, 0),
							PaddingBottom = UDim.new(0.1, 0),
						}),
						Gradient = Roact.createElement("UIGradient", {
							Rotation = 0,
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 251, 103)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(243, 185, 34)),
							}),
						}),
					})
					or nil,
			}),
		}),
	})
end

return function(props)
	local cursor = useCursor(UDim.new(0, 8))
	local tokens = useTokens()

	local styleMetadata = useStyleMetadata()
	local themeName = styleMetadata.ThemeName

	local ref = React.useRef(nil)
	local fitToViewport = FFlagBuyRobuxPageFitToViewport and props.fitToViewport
	React.useEffect(function()
		local current = ref.current
		if not fitToViewport or current == nil then
			return nil
		end
		local v = if props.selected then 1.2 else 1
		local udim = UDim2.fromScale(v, v)
		if current.Size == udim then
			return nil
		end
		local tween = TweenService:Create(current, tweenInfo, { Size = udim })
		tween:Play()
		return function()
			tween:Cancel()
		end
	end, { props.selected, fitToViewport, props.robuxAmount ~= nil })

	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			moreRobux = {
				key = "IAPExperience.BuyRobux.Text.MoreRobux2",
				params = {
					robux = formatNumber(LocalizationService.RobloxLocaleId, props.robuxMoreAmount or 0),
				},
			},
		},
		render = function(p)
			return withStyle(function(p2)
				if props.scale == nil then
					props.scale = 0.65
				end
				return renderWithProviders(props, p, p2, cursor, themeName, tokens, ref)
			end)
		end,
	})
end