local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local DataHydration = require(parent.DataHydration)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)
local getGameItemDetailsUrl = require(ExperienceStoreServerDrivenUi.Api.getGameItemDetailsUrl)
local getGameItemDetailsPageKey = require(ExperienceStoreServerDrivenUi.Utils.getGameItemDetailsPageKey)
local reportMissingGameItemFields = require(ExperienceStoreServerDrivenUi.Utils.reportMissingGameItemFields)

local FStringDebugGameItemDetailsMockPageIdentifier = require(ExperienceStoreServerDrivenUi.Flags.FStringDebugGameItemDetailsMockPageIdentifier)
local FFlagSduiToggleGamePassVote = require(parent.SharedFlags).FFlagSduiToggleGamePassVote

local function markGamePassVoteUnavailableIfMissing(p, p2) -- 1 equivalent call inferred from this helper
	if p.itemType ~= GameItemType.GamePass then
		return
	end
	local hydration_data = if p2 then p2.hydration_data else nil
	local gamePassVote = if hydration_data then hydration_data.gamePassVote else nil
	if gamePassVote == nil or gamePassVote[p.itemId] == nil then
		DataHydration.Game.getGamePassVoteStore(false).markGamePassVoteUnavailable(p.itemId)
	end
end

local function fetchGameItemDetailsPageIfNeeded(p, loadTimer, flag: boolean?)
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local game_item_details_page = ServiceContractsProto.apppageplatform.devstore.game_item_details_page

	return getSduiApiStore().fetchIfNeeded({
		responseType = if FStringDebugGameItemDetailsMockPageIdentifier ~= ""
			then SduiResponseType.ProtobufJson
			else SduiResponseType.Protobuf,
		url = getGameItemDetailsUrl(p),
		surfaceKey = AppPage.GameItemDetails,
		configKey = getGameItemDetailsPageKey(p.itemType, p.itemId),
		loadTimer = loadTimer,
		apiProto = game_item_details_page.GameItemDetailsPageResponse,

		onSuccess = function(_, p2)
			reportMissingGameItemFields(p, p2)
			if FFlagSduiToggleGamePassVote then
				markGamePassVoteUnavailableIfMissing(p, p2) -- inferred equivalent call
			end
		end,
	}, flag)
end

return fetchGameItemDetailsPageIfNeeded