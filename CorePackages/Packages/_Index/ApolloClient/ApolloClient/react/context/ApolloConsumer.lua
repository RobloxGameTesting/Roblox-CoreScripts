-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local getApolloContext = require(script.Parent.ApolloContext).getApolloContext
local invariant = require(Package.jsutils.invariant).invariant

local ApolloClient = require(Package.core.ApolloClient)

function ApolloConsumer(props)
	local ApolloContext = getApolloContext()
	return React.createElement(ApolloContext.Consumer, nil, function(context)
		invariant(
			context and context.client,
			'Could not find "client" in the context of ApolloConsumer. Wrap the root component in an <ApolloProvider>.'
		)

		return props.children(context.client)
	end)
end

return { ApolloConsumer = ApolloConsumer }