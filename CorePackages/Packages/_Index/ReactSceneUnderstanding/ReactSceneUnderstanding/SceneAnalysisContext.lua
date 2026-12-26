local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local React = require(ReactSceneUnderstanding.Parent.React)
local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)

local useState = React.useState

local context = React.createContext(nil)

local function SceneAnalysisProvider(props)
	local sourceAssets, setSourceAssets = useState({})
	local assetsInView, setAssetsInView = useState({})
	local assetsInRange, setAssetsInRange = useState({})
	local audibleSounds, setAudibleSounds = useState({})

	return React.createElement(context.Provider, {
		value = {
			rangeQueryOptions = props.rangeQueryOptions,
			viewportQueryOptions = props.viewportQueryOptions,
			dataModelTraversalOptions = props.dataModelTraversalOptions,

			sourceAssets = sourceAssets,
			setSourceAssets = setSourceAssets,
			assetsInView = assetsInView,
			setAssetsInView = setAssetsInView,
			assetsInRange = assetsInRange,
			setAssetsInRange = setAssetsInRange,
			audibleSounds = audibleSounds,
			setAudibleSounds = setAudibleSounds,
		},
	}, props.children)
end

local function use()
	local context2 = React.useContext(context)

	if context2 then
		return context2
	end
	error(
		"attempt to use SceneAnalysisContext with no provider. Add `ReactSceneUnderstanding.SceneAnalysisProvider` to the React tree and try again"
	)
end

return {
	Provider = SceneAnalysisProvider,
	use = use,
}