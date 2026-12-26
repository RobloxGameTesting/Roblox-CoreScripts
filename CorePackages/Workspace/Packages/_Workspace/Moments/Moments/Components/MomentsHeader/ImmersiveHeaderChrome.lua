local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local Constants = require(Moments.Constants)
local useChromeRatio = require(Moments.Hooks.useChromeRatio)

local FFlagMomentsImmersiveHeaderFadeOut = require(Moments.Flags.FFlagMomentsImmersiveHeaderFadeOut)

local function ImmersiveHeaderChrome(props)
	local ratio = useChromeRatio()

	local FFlagMomentsImmersiveHeaderFadeOut2 = FFlagMomentsImmersiveHeaderFadeOut

	local state, setState = React.useState(function()
		return FFlagMomentsImmersiveHeaderFadeOut2 and ratio:getValue() < 1
	end)

	React.useEffect(function()
		if not FFlagMomentsImmersiveHeaderFadeOut2 then
			return
		end

		local function applyRatio(value: number) -- 1 equivalent call inferred from this helper
			local flag = value < 1
			setState(function(flag2: boolean): boolean
				if flag2 == flag then
					return flag2
				end
				return flag
			end)
		end

		applyRatio(ratio:getValue()) -- inferred equivalent call
		return React.__subscribeToBinding(ratio, applyRatio)
	end, { ratio, FFlagMomentsImmersiveHeaderFadeOut2 })

	local height, setHeight = React.useBinding(0)
	local callback = React.useCallback(function(guiObject)
		setHeight(guiObject.AbsoluteSize.Y)
	end, {})

	local position = React.joinBindings({
		ratio = ratio,
		height = height,
	}):map(function(value)
		return UDim2.new(0, 0, 0, (value.ratio - 1) * value.height)
	end)

	local props2 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Interactable = ratio:map(function(value: number)
			return value > 0.01
		end),
		ZIndex = Constants.DisplayOrder.FeedTopBar,
		[React.Tag] = "data-testid=--moments-immersive-header-chrome",
	}

	if not FFlagMomentsImmersiveHeaderFadeOut then
		props2.Position = position
		props2[React.Change.AbsoluteSize] = callback
	end

	local text = "Frame"

	if FFlagMomentsImmersiveHeaderFadeOut2 and state then
		text = "CanvasGroup"
		props2.GroupTransparency = ratio:map(function(value: number)
			return 1 - value
		end)
	end

	return React.createElement(text, props2, {
		Header = React.createElement(
			View,
			{ tag = "size-full-0 auto-y" },
			props.children
		),
	})
end

return ImmersiveHeaderChrome