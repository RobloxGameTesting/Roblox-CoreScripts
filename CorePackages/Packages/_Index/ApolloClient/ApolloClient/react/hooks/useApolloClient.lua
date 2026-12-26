-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local UseApolloClient = {}

local React = require(parent.React)
local invariant = require(Package.jsutils.invariant).invariant
local getApolloContext = require(Package.react.context).getApolloContext

local core = require(Package.core)

function useApolloClient()
	local context = React.useContext(getApolloContext())
	local client = context.client
	invariant(
		client,
		"No Apollo Client instance can be found. Please ensure that you have called `ApolloProvider` higher up in your tree."
	)

	return client
end
UseApolloClient.useApolloClient = useApolloClient

return UseApolloClient