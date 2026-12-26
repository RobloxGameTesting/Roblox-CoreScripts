local parent = script.Parent.Parent.Parent
local Object = require(parent.LuauPolyfill).Object

local ApolloContext = require(script.ApolloContext)
local ApolloConsumer = require(script.ApolloConsumer)
local ApolloProvider = require(script.ApolloProvider)
local result = Object.assign({}, ApolloContext, ApolloConsumer, ApolloProvider)

return result