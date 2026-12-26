-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)

local React = require(parent.React)

local getApolloContext = require(script.Parent.ApolloContext).getApolloContext
local invariant = require(Package.jsutils.invariant).invariant

local ApolloClient = require(Package.core.ApolloClient)

function ApolloProvider(props)
	local ApolloContext = getApolloContext()
	return React.createElement(ApolloContext.Consumer, nil, function(context)
		if context == nil then
			context = {}
		end
		if props.client and context.client ~= props.client then
			context.client = props.client
		end
		invariant(
			context.client,
			'ApolloProvider was not passed a client instance. Make sure you pass in your client via the "client" prop.'
		)

		return React.createElement(ApolloContext.Provider, { value = context }, props.children)
	end)
end

return { ApolloProvider = ApolloProvider }