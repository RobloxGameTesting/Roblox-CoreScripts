local parent = script.Parent
local parent2 = parent.Parent

return {
	Localization = require(parent2.Localization),
	Promise = require(parent2.Promise),
	UrlBuilder = require(parent2.UrlBuilder).UrlBuilder,
	UrlBase = require(parent2.UrlBuilder).UrlBase,
	Fetch = require(parent2.Fetch),
	Base64 = require(parent2.AuthCommon).Utils.Base64,
}