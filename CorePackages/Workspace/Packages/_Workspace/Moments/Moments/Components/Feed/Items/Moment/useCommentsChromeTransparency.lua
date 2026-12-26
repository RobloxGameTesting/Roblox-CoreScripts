local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getCommentsSheetStore = require(Moments.Components.Comments.Sheet.getCommentsSheetStore)
local MomentContext = require(script.Parent.MomentContext)

local v = {
	duration = MomentContext.SCRUB_FADE_SECONDS,
	easingStyle = Enum.EasingStyle.Quad,
}

local function useCommentsChromeTransparency(p: string?)
	local computed = React.useMemo(function()
		local commentsSheetStore = getCommentsSheetStore(false)
		return Signals.createComputed(function(p2)
			return p ~= nil and commentsSheetStore.getIsOpen(p2) and commentsSheetStore.getFeedItemId(p2) == p
		end)
	end, { p or false })
	local signalState = SignalsReact.useSignalState(computed)

	local state, setState = React.useState(signalState)
	local callback = React.useCallback(function(x: number)
		if x <= 0 then
			setState(false)
		end
	end, {})
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if signalState then 1 else 0, callback)

	React.useEffect(function()
		if signalState then
			setState(true)
		end
		fn(ReactOtter.ease(if signalState then 1 else 0, v))
	end, { signalState })

	return if signalState or state then animatedBinding else nil
end

return useCommentsChromeTransparency