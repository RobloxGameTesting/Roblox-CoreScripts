-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local HttpLink2 = {}
local core = require(script.Parent.Parent.core)
local ApolloLink = core.ApolloLink

local selectHttpOptionsAndBody = require(script.Parent.selectHttpOptionsAndBody)

local createHttpLink = require(script.Parent.createHttpLink).createHttpLink

local HttpLink = setmetatable({}, { __index = ApolloLink })
HttpLink.__index = HttpLink

function HttpLink.new(options)
	if options == nil then
		options = {}
	end
	local self = setmetatable(ApolloLink.new(createHttpLink(options).request), HttpLink)
	self.options = options
	return self
end
HttpLink2.HttpLink = HttpLink

return HttpLink2