local parent = script.Parent
local parent2 = parent.Parent

local Url = require(parent2.Http).Url

local translate = require(parent.translate)

local dict = {
	PersonalizedRecommendations = "personalized-recommendations",
	AccountDataDeactivationAndDeletion = "privacy/AccountDataDeactivationAndDeletion",
}

local dict2 = {
	PersonalizedRecommendations = "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations",
	AccountDataDeactivationAndDeletion = "Feature.AccountSettings.Heading.Tab.Privacy",
}

local function getUrl(key: string): string
	return `{Url.WWW_URL}my/account#!/{dict[key]}`
end

local function getTitle(key: string)
	return translate(dict2[key])
end

return {
	PersonalizedRecommendations = "PersonalizedRecommendations",
	AccountDataDeactivationAndDeletion = "AccountDataDeactivationAndDeletion",
	getUrl = getUrl,
	getTitle = getTitle,
}