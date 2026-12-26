local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local tutils = require(parent.tutils)
local Foundation = require(parent.Foundation)
local ReactOtter = require(parent.ReactOtter)
local SharedFlags = require(parent.SharedFlags)

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local defineFastInt = game:DefineFastInt("AXBuyDelayMilliseconds", 1000)
local duration = defineFastInt / 1000

local function CheckoutBuyButton(props)
	local tokens = Foundation.Hooks.useTokens()

	local state, setState = React.useState(false)
	local callback = React.useCallback(function()
		setState(true)
	end, { state })
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, callback)

	React.useEffect(function()
		if not state then
			fn(ReactOtter.ease(0, {
				duration = duration,
				easingStyle = Enum.EasingStyle.Linear,
			}))
		end
	end, { state })

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y fill",
		LayoutOrder = if FFlagAXMISWithBlackbird then props.LayoutOrder else nil,
	}, {
		BuyButton = React.createElement(Foundation.Button, {
			text = props.label,
			onActivated = props.onCheckoutButtonActivated,
			variant = Foundation.Enums.ButtonVariant.Emphasis,
			size = Foundation.Enums.ButtonSize.Medium,
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			isDisabled = not state or props.isPurchasing,
			isLoading = props.isPurchasing,
			testId = "CheckoutBuyButton_BuyButton",
		}),
		CooldownBar = React.createElement(Foundation.View, {
			isDisabled = true,
			backgroundStyle = {
				Color3 = tokens.Color.Surface.Surface_0.Color3,
				Transparency = 0.5,
			},
			Position = UDim2.fromScale(1, 0),
			Size = animatedBinding:map(function(value)
				return UDim2.fromScale(-value, 1)
			end),
		}),
	})
end

return React.memo(CheckoutBuyButton, tutils.deepEqual)