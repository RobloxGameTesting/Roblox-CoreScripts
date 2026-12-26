local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local context = React.createContext(nil)

local function LoaderProvider(props)
	local ref = React.useRef({})
	local ref2 = React.useRef(props.loaders)
	ref2.current = props.loaders

	React.useEffect(function()
		if not props.open then
			ref.current = {}
		end
	end, { props.open })

	local current = React.useRef({ registryRef = ref2, cacheRef = ref }).current
	return React.createElement(context.Provider, { value = current }, props.children)
end

local function useLoaderContext()
	local context2 = React.useContext(context)
	if not context2 then
		error("useLoaderContext must be used within a <LoaderProvider>")
	end
	return context2
end

return {
	LoaderContext = context,
	LoaderProvider = LoaderProvider,
	useLoaderContext = useLoaderContext,
}