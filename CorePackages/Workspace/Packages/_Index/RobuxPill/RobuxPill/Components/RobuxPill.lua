local robuxPill = script:FindFirstAncestor("RobuxPill")
local parent = robuxPill.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Icon = Foundation.Icon
local Button = Foundation.Button
local Skeleton = Foundation.Skeleton
local FillBehavior = Foundation.Enums.FillBehavior
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius

local FFlagRobuxPillSingleFocusTarget = require(robuxPill.Flags.FFlagRobuxPillSingleFocusTarget)

local function numWithCommas(robuxBalance: number): (string, number) -- 1 equivalent call inferred from this helper
	return tostring(robuxBalance):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function RobuxPill(props, ref)
	local tokens = useTokens()
	local v = props.showBorder == nil or props.showBorder
	local selectable = if FFlagRobuxPillSingleFocusTarget then false else nil
	return React.createElement(Foundation.View, {
		tag = {
			["size-full-1400 padding-medium"] = props.isCompact == true,
			["size-full-0 auto-y"] = props.isCompact ~= true,
			["padding-xlarge"] = not props.isCompact and v,
			["padding-x-medium padding-y-xlarge"] = not props.isCompact and not v,
		},
		onActivated = props.onBuyActivated,
		LayoutOrder = props.layoutOrder,
		ref = ref,
		testId = "robux-pill",
		stroke = if v
			then {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = tokens.Color.Stroke.Default.Transparency,
				Thickness = tokens.Stroke.Standard,
			}
			else nil,

		cornerRadius = if v then UDim.new(0, tokens.Radius.Medium) else nil,
	}, {
		RobuxContainer = React.createElement(Foundation.View, {
			tag = {
				["row align-y-center position-center-left anchor-center-left auto-xy"] = true,
				["gap-medium"] = props.isCompact == true,
				["gap-small"] = props.isCompact ~= true,
			},
			testId = "robux-container",
		}, {
			RobuxIcon = React.createElement(Icon, {
				name = IconName.Robux,

				size = if props.isCompact then IconSize.Large else IconSize.Medium,
				LayoutOrder = 1,
				testId = "robux-icon",
			}),
			RobuxAmount = if props.robuxBalance == nil
				then React.createElement(
					Foundation.View,
					{ tag = "size-2500-800", LayoutOrder = 2 },
					{
						Skeleton = React.createElement(Skeleton, {
							radius = Radius.Medium,
							testId = "robux-balance-skeleton",
						}),
					}
				)
				else React.createElement(Text, {
					Size = UDim2.new(0.5, 0, 0, 0),
					tag = {
						["auto-y text-align-x-left text-truncate-end content-emphasis"] = true,
						["text-heading-small"] = props.isCompact == true,
						["text-title-large"] = props.isCompact ~= true,
					},
					Text = numWithCommas(props.robuxBalance), -- inferred equivalent call
					LayoutOrder = 2,
				}),
		}),
		BuyRobuxButton = if props.isCompact
			then React.createElement(Foundation.View, {
				Position = UDim2.new(1, 0, 0.5, 0),
				tag = "anchor-center-right auto-xy",
				sizeConstraint = { MinSize = Vector2.new(84, 0) },
				testId = "buy-robux-button-container",
			}, {
				Button = React.createElement(Button, {
					text = props.buyButtonText,
					size = InputSize.Small,
					Selectable = selectable,
					onActivated = props.onBuyActivated,
					fillBehavior = FillBehavior.Fill,
					testId = props.buyButtonTestId,
				}),
			})
			else React.createElement(Button, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				text = props.buyButtonText,
				size = InputSize.Small,
				Selectable = selectable,
				onActivated = props.onBuyActivated,
				testId = props.buyButtonTestId,
			}),
	})
end

return React.memo(React.forwardRef(RobuxPill))