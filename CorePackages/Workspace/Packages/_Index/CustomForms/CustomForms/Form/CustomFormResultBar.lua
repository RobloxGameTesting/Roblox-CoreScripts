local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ReactOtter = require(parent.ReactOtter)

local options = {
	dampingRatio = 1,
	frequency = 2.5,
}

local function CustomFormResultBar(props)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local tokens = Foundation.Hooks.useTokens()
	local localization = useLocalization({
		caption = { "Feature.CustomForms.Label.Percent", number = props.percentage },
	})
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	local isSelected = props.isSelected == true

	React.useEffect(function()
		fn(
			if reducedMotion then ReactOtter.instant(props.percentage) else ReactOtter.spring(props.percentage, options)
		)
	end, { props.percentage, reducedMotion })

	return React.createElement(Foundation.View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["size-full-0 auto-y stroke-standard radius-medium clip"] = true,
			["stroke-emphasis"] = isSelected,
			["stroke-default"] = not isSelected,
		},
		testId = props.testId,
	}, {
		Fill = React.createElement(Foundation.View, {
			Size = animatedBinding:map(function(value: number)
				return UDim2.fromScale(math.clamp(value / 100, 0, 1), 1)
			end),
			ZIndex = 1,
			tag = {
				["radius-medium"] = true,
				["bg-shift-300"] = isSelected,
				["bg-shift-200"] = not isSelected,
			},
			testId = `{props.testId}--bar`,
		}),
		Content = React.createElement(
			Foundation.View,
			{ ZIndex = 2, tag = "row align-y-center gap-small size-full-0 auto-y padding-x-medium padding-y-medium" },
			{
				Label = React.createElement(Foundation.Text, {
					Text = props.label,
					LayoutOrder = 1,
					tag = {
						["fill auto-y text-body-large text-wrap text-align-x-left content-emphasis"] = true,
					},
				}),
				Check = if isSelected and props.viewerUserId
					then React.createElement(Foundation.AvatarIcon, {
						userId = props.viewerUserId,
						size = Foundation.Enums.AvatarIconSize.Medium,

						backgroundStyle = tokens.Color.Shift.Shift_400,
						LayoutOrder = 2,
						testId = `{props.testId}--selected`,
					})
					elseif isSelected then React.createElement(Foundation.Icon, {
						name = Foundation.Enums.IconName.CircleCheck,
						size = Foundation.Enums.IconSize.Small,
						LayoutOrder = 2,
						testId = `{props.testId}--selected`,
					})
					else nil,

				Caption = React.createElement(Foundation.Text, {
					Text = localization.caption,
					LayoutOrder = 3,
					testId = `{props.testId}--caption`,
					tag = {
						["auto-xy text-body-large text-align-x-right"] = true,
						["content-emphasis"] = isSelected,
						["content-default"] = not isSelected,
					},
				}),
			}
		),
	})
end

return React.memo(CustomFormResultBar)