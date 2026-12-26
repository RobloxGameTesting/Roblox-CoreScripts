local parent = script.Parent.Parent
local Utils = require(parent.SocialCommon).Utils
local buildApiSiteUrl = Utils.buildApiSiteUrl

return buildApiSiteUrl("apis") .. "/look-api/v1/looks/purchase-details"