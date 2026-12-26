local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local RoduxUsers = dependencies.RoduxUsers
local convertActions = dependencies.convertActions
local llama = dependencies.llama
local usersActionAdaptor = dependencies.usersActionAdaptor
local usersOmniActionAdaptor = require(script.Parent.usersOmniActionAdaptor)

local options = {
	byUserId = {},
	byUsername = {},
}

local result = RoduxUsers.installReducer()

local function fn(p) -- 1 equivalent call inferred from this helper
	return llama.Dictionary.join(usersActionAdaptor(RoduxUsers), usersOmniActionAdaptor(p))
end

return function(p)
	return convertActions(result, fn(p), options) -- inferred equivalent call
end