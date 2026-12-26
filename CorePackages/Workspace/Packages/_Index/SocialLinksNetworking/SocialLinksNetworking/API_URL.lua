local parent = script.Parent.Parent
local Utils = require(parent.SocialCommon).Utils
local buildApiSiteUrl = Utils.buildApiSiteUrl

return buildApiSiteUrl("accountinformation")