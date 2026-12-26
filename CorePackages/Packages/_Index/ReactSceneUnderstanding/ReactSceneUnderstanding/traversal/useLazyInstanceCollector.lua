local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local Cryo = require(ReactSceneUnderstanding.Parent.Cryo)
local React = require(ReactSceneUnderstanding.Parent.React)
local ReactUtils = require(ReactSceneUnderstanding.Parent.ReactUtils)
local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)

local DataModelTraversalOptions = SceneUnderstanding.DataModelTraversalOptions

local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState
local usePrevious = ReactUtils.usePrevious

local function useLazyInstanceCollector(p, callback, p2)
	local dataModelTraversalOptions = DataModelTraversalOptions.new(p2)

	local previous = usePrevious(p2)

	local lazyInstanceCollector = useMemo(function()
		return SceneUnderstanding.createLazyInstanceCollector(p, callback, p2)
	end, Cryo.List.join(p, { callback }))

	local state, setState = useState({})

	if p2 and previous and p2.instanceProcessingLimit ~= previous.instanceProcessingLimit then
		lazyInstanceCollector.setInstancesProcessedPerFrame(dataModelTraversalOptions.instanceProcessingLimit)
	end

	useEffect(function()
		lazyInstanceCollector.onStepped(function(p)
			setState(table.clone(p))
		end)
		lazyInstanceCollector.listen()

		return function()
			lazyInstanceCollector.destroy()
		end
	end, { lazyInstanceCollector })

	return state
end

return useLazyInstanceCollector