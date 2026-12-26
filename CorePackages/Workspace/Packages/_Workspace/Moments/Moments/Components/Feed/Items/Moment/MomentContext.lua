local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)

local createMomentStore = require(script.Parent.createMomentStore)

local MediaPreloadProvider = MomentsCommon.Media.MediaPreloadProvider

local v = {
	duration = 0.08,
	easingStyle = Enum.EasingStyle.Quad,
}

local context = React.createContext(nil)

local function MomentProvider(props)
	local data = props.data

	local momentStore = React.useMemo(function()
		return createMomentStore(data)
	end, { if GetFFlagMomentsRenderPostAssets() then props.dataVersion or false else nil })

	local mediaControllerProvider = MediaPreloadProvider.useMediaControllerProvider()
	local controller, setController = React.useState(nil)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			if mediaControllerProvider == nil then
				return
			end

			local controller = mediaControllerProvider.getControllerMap(p)[data.momentId]
			if controller == nil then
				return
			end

			setController(controller)
		end)

		return effect
	end, { data.momentId, mediaControllerProvider })

	local animationRatio, fn = ReactOtter.useAnimatedBinding(0)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local isScrubbing = momentStore.getIsScrubbing(p)
			fn(ReactOtter.ease(if isScrubbing then 1 else 0, v))
		end)

		return effect
	end, { momentStore })

	local value = React.useMemo(function()
		return {
			momentId = data.momentId,
			controller = controller,
			store = momentStore,
			animationRatio = animationRatio,
		}
	end, {
		data.momentId,
		controller,
		momentStore,
		animationRatio,
	})

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useMoment()
	local context2 = React.useContext(context)
	if context2 == nil then
		error("useMoment must be used within a MomentProvider")
	end
	return context2
end

return table.freeze({
	Context = context,
	Provider = MomentProvider,
	useMoment = useMoment,
	SCRUB_FADE_SECONDS = v.duration,
})