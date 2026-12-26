local parent = script.Parent
local parent2 = parent.Parent

local Utils = require(parent2.SocialCommon).Utils
local buildApiSiteUrl = Utils.buildApiSiteUrl

return buildApiSiteUrl("apis")