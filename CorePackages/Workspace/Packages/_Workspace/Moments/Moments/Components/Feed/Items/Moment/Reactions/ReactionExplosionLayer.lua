local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local useSignalState = SignalsReact.useSignalState

local ReactionEffectsContext = require(script.Parent.ReactionEffectsContext)
local reactionsConstants = require(script.Parent.reactionsConstants)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local ReactionExplosion = if FFlagMomentsUseSharedReactions
	then require(parent.Reactions.ReactionExplosion)
	else require(script.Parent.ReactionExplosion)

local useReactionEffects = ReactionEffectsContext.useReactionEffects
local EXPLOSION_LAYER_ZINDEX = reactionsConstants.EXPLOSION_LAYER_ZINDEX

local signal = Signals.createSignal({})

local function ReactionExplosionLayer()
	local reactionEffects = useReactionEffects()
	local v = if reactionEffects ~= nil then reactionEffects.getExplosions else signal
	local signalState = useSignalState(v)

	local children = {}
	for _, state in signalState do
		children[`explosion_{state.id}`] = React.createElement(ReactionExplosion, {
			reactionType = state.reactionType,
			position = UDim2.fromOffset(state.originLocal.X, state.originLocal.Y),
			onComplete = function()
				if reactionEffects ~= nil then
					reactionEffects.onExplosionComplete(state.id)
				end
			end,
		})
	end

	return React.createElement(View, {
		ref = if reactionEffects ~= nil then reactionEffects.layerRef else nil,
		tag = "size-full",
		BackgroundTransparency = 1,
		ZIndex = EXPLOSION_LAYER_ZINDEX,
	}, children)
end

return React.memo(ReactionExplosionLayer)