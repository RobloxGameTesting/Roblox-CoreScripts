local MergedResolvers = {}

local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local utils = require(script.Parent.Parent.utils)
local mergeResolvers = utils.mergeResolvers

local default = require(script.Parent.UserResolver).default
local default2 = require(script.Parent.PlayerResolver).default
local default3 = require(script.Parent.OmniFeed).default
local default4 = require(script.Parent.ScalarResolver).default
local VirtualEventResolver = require(script.Parent.VirtualEventResolver)
local ExperienceResolver = require(script.Parent.ExperienceResolver)
local ProfileInsightsResolver = require(script.Parent.ProfileInsightsResolver)
local default5 = require(script.Parent.AmpUpsellResolver).default
local UserProfileResolver = require(script.Parent.UserProfileResolver)
local FriendsResolver = require(script.Parent.FriendsResolver)
local ShareLinkResolver = require(script.Parent.ShareLinkResolver)

local default6 = mergeResolvers({
	default,
	default2,
	default3,
	default4,
	VirtualEventResolver,
	ExperienceResolver,
	ProfileInsightsResolver,
	default5,
	UserProfileResolver,
	FriendsResolver,
	ShareLinkResolver,
})
MergedResolvers.default = default6

return MergedResolvers