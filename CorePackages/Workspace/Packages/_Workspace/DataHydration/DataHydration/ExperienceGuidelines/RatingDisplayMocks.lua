local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)

local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local v = {
	sourceType = "RATING_SOURCE_TYPE_RA",
	source = "PEGI",
	rating = "PEGI 7",
	fullIconVariant = {
		contentId = "rbxassetid://0",
		widthPx = 64,
		heightPx = 78,
		aspectRatio = 0.82,
		contentSource = "CONTENT_SOURCE_ASSETS_REGISTRY",
	},
	minimizedIconVariant = {
		contentId = "rbxassetid://0",
		widthPx = 24,
		heightPx = 29,
		aspectRatio = 0.82,
		contentSource = "CONTENT_SOURCE_ASSETS_REGISTRY",
	},
	localizedDescriptorStrings = { "Mild Violence" },
	iarc = { raid = 2, ageId = 7, productId = "0-00000000", interactiveElementsStrings = { "In-Game Purchases" } },
	tier = "RATING_TIER_NON_MATURE",
}

local v2 = {
	sourceType = "RATING_SOURCE_TYPE_CONTENT_MATURITY",
	source = "Roblox",
	rating = "Moderate",
	fullIconVariant = {
		contentId = "rbxassetid://0",
		widthPx = 64,
		heightPx = 64,
		aspectRatio = 1,
		contentSource = "CONTENT_SOURCE_ASSETS_REGISTRY",
	},
	minimizedIconVariant = {
		contentId = "rbxassetid://0",
		widthPx = 24,
		heightPx = 24,
		aspectRatio = 1,
		contentSource = "CONTENT_SOURCE_ASSETS_REGISTRY",
	},
	localizedDescriptorStrings = { "Moderate Violence" },
	contentMaturity = { creatorOverrides = "" },
	tier = "RATING_TIER_MATURE",
}

local function bodyOf(p) -- 1 equivalent call inferred from this helper
	local body = p.body
	assert(typeof(body) == "string", "rating display mock expects a JSON string body")
	return body
end

local function createRatingDisplayMockNetwork(byUniverseId)
	local function ratingFor(universeId: number) -- 1 equivalent call inferred from this helper
		local entry = byUniverseId[universeId]
		if entry == nil then
			return nil
		end
		local clone = table.clone(entry)
		clone.universeId = universeId
		return clone
	end

	return HttpClient.createMockNetwork({
		routes = {
			{
				pattern = "/v2beta1/batch-rating-display",
				respond = function(p)
					local displayRating = {}
					local decoded = HttpService:JSONDecode(bodyOf(p)) -- inferred equivalent call
					for _, universeId in decoded.universeIds do
						local clone = ratingFor(universeId) -- inferred equivalent call
						if clone then
							table.insert(displayRating, clone)
						end
					end
					return { displayRating = displayRating }
				end,
			},
		},
	})
end

return {
	PEGI_7 = v,
	CONTENT_MATURITY_MODERATE = v2,
	createRatingDisplayMockNetwork = createRatingDisplayMockNetwork,
}