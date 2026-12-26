local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local MomentsCommon = require(parent.MomentsCommon)

local View = Foundation.View
local Enums = Foundation.Enums
local usePreferences = Foundation.Hooks.usePreferences

local options = {
	dampingRatio = 0.9,
	frequency = 6,
}

local function MomentSearchDesktopPopover(props)
	local tokens = Foundation.Hooks.useTokens()
	local reducedMotion = usePreferences().reducedMotion
	local screenSize = MomentsCommon.Hooks.useScreenSize()
	local size_1200 = tokens.Size.Size_1200
	local size_600 = tokens.Size.Size_600
	local size_600_2 = tokens.Size.Size_600

	local size_900 = tokens.Size.Size_900
	local xOffset = math.clamp(
		screenSize.X * 0.625,
		math.min(712, math.max(0, screenSize.X - size_1200)),
		1500
	)

	local sum = tokens.Size.Size_200 + tokens.Size.Size_600
	local max = math.max(72, screenSize.Y - size_600 - size_600_2)

	local sum2 = (props.contentHeight or 0) + sum
	local v = if props.fillAvailable then max else math.clamp(math.max(sum2, 72), 72, max)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(72)
	React.useEffect(function()
		if reducedMotion then
			fn(ReactOtter.instant(v))
		else
			fn(ReactOtter.spring(v, options))
		end
	end, { v, reducedMotion, fn })

	local animatedBinding2, fn2 = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		if reducedMotion then
			fn2(ReactOtter.instant(1))
		else
			fn2(ReactOtter.spring(1, options))
		end
	end, { reducedMotion, fn2 })

	local size = animatedBinding:map(function(yOffset: number)
		return UDim2.fromOffset(xOffset, yOffset)
	end)
	local backgroundStyle = animatedBinding2:map(function(value: number)
		local scrim = tokens.Color.Common.Scrim
		return {
			Color3 = scrim.Color3,
			Transparency = 1 - (1 - scrim.Transparency) * value,
		}
	end)

	return React.createElement(
		View,
		{ tag = "size-full", testId = "--moments-search-desktop-popover" },
		{
			Scrim = React.createElement(View, {
				tag = "size-full",
				ZIndex = 1,
				backgroundStyle = backgroundStyle,
				onActivated = props.onDismiss,
				stateLayer = { affordance = Enums.StateLayerAffordance.None },
				testId = "--moments-search-desktop-scrim",
			}),
			Panel = React.createElement(View, {
				ZIndex = 2,
				Position = UDim2.new(0.5, 0, 0, size_600),
				Size = size,
				padding = {
					top = UDim.new(0, tokens.Size.Size_200),
					left = UDim.new(0, size_900),
					right = UDim.new(0, size_900),
					bottom = UDim.new(0, tokens.Size.Size_600),
				},
				tag = {
					["shadow-raised-100"] = true,
					["anchor-top-center"] = true,
					["radius-large"] = true,
					clip = true,
					["bg-surface-0"] = true,
				},
				testId = "--moments-search-desktop-panel",
			}, {
				ClickSink = React.createElement(View, {
					tag = "size-full",
					ZIndex = 0,
					onActivated = function() end,
					stateLayer = { affordance = Enums.StateLayerAffordance.None },
				}),
				Body = React.createElement(
					View,
					{ tag = "size-full col", ZIndex = 1 },
					props.children
				),
			}),
		}
	)
end

return MomentSearchDesktopPopover