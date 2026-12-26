local Leaderboards = script:FindFirstAncestor("Leaderboards")
local parent = Leaderboards.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities

local getExperienceLeaderboardSeeAllUrl = require(Leaderboards.ExperienceLeaderboardSeeAllPage.getExperienceLeaderboardSeeAllUrl)

local getExperienceLeaderboardSeeAllPageKey = require(Leaderboards.ExperienceLeaderboardSeeAllPage.getExperienceLeaderboardSeeAllPageKey)

local initial_tabsByExperienceLeaderboardSeeAllPageKey = {}

local function fetchExperienceLeaderboardSeeAllPageIfNeeded(
	universe_id: string,
	initial_tab: string?,
	loadTimer,
	flag: boolean?
)
	local experienceLeaderboardSeeAllUrl = getExperienceLeaderboardSeeAllUrl()
	local experienceLeaderboardSeeAllPageKey = getExperienceLeaderboardSeeAllPageKey(universe_id)
	local flag2 = initial_tab ~= nil
		and initial_tabsByExperienceLeaderboardSeeAllPageKey[experienceLeaderboardSeeAllPageKey] ~= initial_tab
	initial_tabsByExperienceLeaderboardSeeAllPageKey[experienceLeaderboardSeeAllPageKey] = initial_tab or false

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local see_all = ServiceContractsProto.apppageplatform.experienceleaderboard.see_all

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = experienceLeaderboardSeeAllUrl,
		surfaceKey = AppPage.ExperienceLeaderboardSeeAll,
		configKey = experienceLeaderboardSeeAllPageKey,
		loadTimer = loadTimer,
		apiProto = see_all.ExperienceLeaderboardSeeAllResponse,
		postConfig = {
			contentType = SduiApiStorePostConfigContentType.Proto,
			protoMessage = see_all.ExperienceLeaderboardSeeAllRequest,
			body = see_all.ExperienceLeaderboardSeeAllRequest.new({
				universe_id = tonumber(universe_id),
				initial_tab = initial_tab,
				client_capabilities = SduiCapabilities.buildClientCapabilities(),
				cached_roblox_component_to_template_id = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(
					AppPage.ExperienceLeaderboardSeeAll
				),
			}),
		},
		enableTemplateCache = true,
	}, flag or flag2)

	return experienceLeaderboardSeeAllUrl
end

return fetchExperienceLeaderboardSeeAllPageIfNeeded