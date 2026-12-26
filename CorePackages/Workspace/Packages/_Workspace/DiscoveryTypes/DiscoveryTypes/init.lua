local RoduxTypes = require(script.RoduxTypes)
local SearchLandingPageSurface = require(script.SearchLandingPageSurface)
local PlayabilityStatusEnum = require(script.PlayabilityStatusEnum)
local PlayableUxTreatmentEnum = require(script.PlayableUxTreatmentEnum)
local EnumGameDetailErrorTypes = require(script.EnumGameDetailErrorTypes)
local EnumIgrsRating = require(script.EnumIgrsRating)
local GameCollectionItemTypes = require(script.GameCollectionItemTypes)

local GetFIntLuaAppRecommendedGamesCount = require(script.Flags.GetFIntLuaAppRecommendedGamesCount)
local FFlagEnableTopSongsSort = require(script.Parent.SharedFlags).FFlagEnableTopSongsSort
local FFlagLuaAppUnifyPlayButtonMobileEdp = require(script.Parent.SharedFlags).FFlagLuaAppUnifyPlayButtonMobileEdp
local getFFlagUIBloxUseFoundationButton = require(script.Parent.SharedFlags).UIBlox.GetFFlagUIBloxUseFoundationButton

local parent = script.Parent
local Symbol = require(parent.AppCommonLib).Symbol
local OmniFeedProps = Symbol.named("OmniFeedProps")

return {
	OmniFeedPropsKey = OmniFeedProps,
	Constants = {
		SORT_INDEX_SELECTION_ORDER_MULTIPLIER = 100,
		SORT_SELECTION_ORDER_BASE = -1000,
		DEFAULT_GAME_FETCH_COUNT = 40,
		GAME_CAROUSEL_CHILD_PADDING = 12,
		GAME_CAROUSEL_PADDING = 15,
		GAME_CAROUSEL_SIDE_COMPACT_PADDING = 24,
		GAME_CAROUSEL_SIDE_WIDE_PADDING = 48,
		GAME_DETAILS_ACTION_BAR_HEIGHT =
			if FFlagLuaAppUnifyPlayButtonMobileEdp or getFFlagUIBloxUseFoundationButton() then 50 else 48,
		GAME_GRID_CHILD_PADDING = 12,
		GAME_GRID_PADDING = 15,
		GAME_GRID_TILE_FOOTER_HEIGHT = 70,

		MAX_RECOMMENDED_GAMES_FETCH_COUNT = GetFIntLuaAppRecommendedGamesCount(),
	},
	DataSourceType = {
		DiscoveryApi = "DiscoveryApi",
		ExploreApi = "ExploreApi",
		GamesApi = "GamesApi",
		Local = "Local",
		OmniAutocompleteApi = "OmniAutocompleteApi",
		SearchApi = "SearchApi",
		Unknown = "Unknown",
	},
	ExperienceDetailsNoticeType = { InExperiencePurchase = "InExperiencePurchase" },
	ExploreContentType = require(script.ExploreContentType),
	GameBasicStatsLayoutType = require(script.GameBasicStatsLayoutType),
	GameCardLayoutType = require(script.GameCardLayoutType),
	EnumGameDetailErrorTypes = require(script.EnumGameDetailErrorTypes),
	EnumIgrsRating = EnumIgrsRating,
	GameMediaImageType = require(script.GameMediaImageType),
	GameSortGroups = require(script.GameSortGroups),
	GameTopicIds = require(script.GameTopicIds),
	OmniRecommendationsContentType = require(script.OmniRecommendationsContentType),
	OmniFeedTypes = require(script.OmniFeedTypes),
	OmniFeedConstants = require(script.OmniFeedConstants),
	PlayabilityStatusEnum = PlayabilityStatusEnum,
	PlayableUxTreatmentEnum = PlayableUxTreatmentEnum,
	SearchSourceEvent = require(script.SearchSourceEvent),
	SearchTextTopicIds = require(script.SearchTextTopicIds),
	SearchLandingPageSurface = SearchLandingPageSurface,
	SortContentType = if FFlagEnableTopSongsSort then require(script.SortContentType) else nil,
	GameCollectionItemTypes = GameCollectionItemTypes,
	["jest.config"] = script["jest.config"],
}