local Core = {}
local Package = script.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local invariant = require(Package.jsutils.invariant).invariant
local DEV = require(Package.utilities).DEV
invariant(typeof(DEV) == "boolean", tostring(DEV))

Core.empty = require(script.empty).empty
Core.from = require(script.from).from
Core.split = require(script.split).split
Core.concat = require(script.concat).concat
Core.execute = require(script.execute).execute

local ApolloLink = require(script.ApolloLink)
Core.ApolloLink = ApolloLink.ApolloLink

local types = require(script.types)
Object.assign(Core, types)

return Core