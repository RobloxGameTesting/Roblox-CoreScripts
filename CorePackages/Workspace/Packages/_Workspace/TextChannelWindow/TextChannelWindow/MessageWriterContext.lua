local parent = script.Parent.Parent

local React = require(parent.React)
local Message = require(script.Parent.Message)

local context = React.createContext(nil)

local function Provider(props)
	local value = React.useMemo(function()
		return {
			write = props.upsertMessage,
			remove = props.removeMessage,
		}
	end, { props.upsertMessage, props.removeMessage })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useMessageWriter()
	return React.useContext(context)
end

return {
	Context = context,
	Provider = Provider,
	useMessageWriter = useMessageWriter,
}