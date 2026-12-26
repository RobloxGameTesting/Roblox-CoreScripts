local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)

local context = React.createContext(nil)

local function MediaPreloadProvider(props)
	return React.createElement(context.Provider, { value = props.controllerProvider }, props.children)
end

local function useMediaControllerProvider()
	return React.useContext(context)
end

return {
	Provider = MediaPreloadProvider,
	Context = context,
	useMediaControllerProvider = useMediaControllerProvider,
}