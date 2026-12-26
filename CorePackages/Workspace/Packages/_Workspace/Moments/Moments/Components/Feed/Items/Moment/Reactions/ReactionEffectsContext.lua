local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local usePreferences = Foundation.Hooks.usePreferences

local reactionsConstants = require(script.Parent.reactionsConstants)
local MAX_CONCURRENT_EXPLOSIONS = reactionsConstants.MAX_CONCURRENT_EXPLOSIONS

local context = React.createContext(nil)

local function ReactionEffectsProvider(props)
	local reducedMotion = usePreferences().reducedMotion

	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(reducedMotion)
	ref3.current = reducedMotion

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal({})
		return { get = signal, set = set }
	end, {})

	local value = React.useMemo(function()
		local function spawnExplosion(reactionType, vector2: Vector2?)
			local current = ref2.current

			if ref3.current or current == nil then
				return
			end
			local result2 = result.get(false)
			if #result2 >= MAX_CONCURRENT_EXPLOSIONS then
				return
			end

			local originLocal
			if vector2 ~= nil then
				originLocal = vector2 - current.AbsolutePosition
			else
				originLocal = current.AbsoluteSize / 2
			end

			ref.current += 1
			local v = {
				id = ref.current,
				reactionType = reactionType,
				originLocal = originLocal,
			}
			local clone = table.clone(result2)
			table.insert(clone, v)
			result.set(clone)
		end

		local function onExplosionComplete(id: number)
			local result2 = result.get(false)
			local list = {}
			for _, v in result2 do
				if v.id ~= id then
					table.insert(list, v)
				end
			end
			result.set(list)
		end

		return {
			spawnExplosion = spawnExplosion,
			getExplosions = result.get,
			onExplosionComplete = onExplosionComplete,
			layerRef = ref2,
		}
	end, { result })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useReactionEffects()
	return React.useContext(context)
end

return {
	Context = context,
	Provider = ReactionEffectsProvider,
	useReactionEffects = useReactionEffects,
}