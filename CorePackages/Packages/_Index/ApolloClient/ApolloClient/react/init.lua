local React = {}
local parent = script.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local invariant = require(parent.jsutils.invariant).invariant
local DEV = require(parent.utilities).DEV
invariant(typeof(DEV) == "boolean", tostring(DEV))

local context = require(script.context)
React.ApolloProvider = context.ApolloProvider
React.ApolloConsumer = context.ApolloConsumer
React.getApolloContext = context.getApolloContext
React.resetApolloContext = context.resetApolloContext

local hooks = require(script.hooks)
Object.assign(React, hooks)

local parser = require(script.parser)

React.DocumentType = parser.DocumentType
React.operationName = parser.operationName
React.parser = parser.parser

local types = require(script.types.types)
Object.assign(React, types)

return React