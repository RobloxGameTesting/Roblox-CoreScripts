local Players = game:GetService("Players")
local Badges = script:FindFirstAncestor("Badges")
local parent = Badges.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getBadgeDetailsPageKey = require(script.Parent.getBadgeDetailsPageKey)

local function getLocalPlayerUserId(): string? -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return nil
	end
	local userId = localPlayer.UserId
	if userId <= 0 then
		return nil
	end
	return tostring(userId)
end

local function fetchBadgeDetailsPage(badge_id: string, loadTimer)
	local localPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local badge_details_page = ServiceContractsProto.apppageplatform.badges.badge_details_page
	local getBadgeDetailsPostUrl = require(Badges.BadgesSeeAllPage.getBadgeDetailsPostUrl)
	local sduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
	local sduiCapabilities = SduiSharedUtilities.SduiCapabilities
	local badgeDetailsPostUrl = getBadgeDetailsPostUrl()
	local pageEntryFormat = ServiceContractsProto.apppageplatform.shared.page_entry_content.PageEntryFormat
	local badgeDetailsPageRequest = badge_details_page.BadgeDetailsPageRequest.new({
		badge_id = tonumber(badge_id),
		user_id = if localPlayerUserId then tonumber(localPlayerUserId) else nil,
		page_entry_format = pageEntryFormat.toNumber("PAGE_ENTRY_FORMAT_UNIVERSAL"),
		client_capabilities = sduiCapabilities.buildClientCapabilities(),
	})

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = badgeDetailsPostUrl,
		surfaceKey = AppPage.BadgeDetails,
		configKey = getBadgeDetailsPageKey(badge_id),
		loadTimer = loadTimer,
		apiProto = badge_details_page.BadgeDetailsPageV2Response,
		postConfig = {
			contentType = sduiApiStorePostConfigContentType.Proto,
			protoMessage = badge_details_page.BadgeDetailsPageRequest,
			body = badgeDetailsPageRequest,
		},
	})
end

return fetchBadgeDetailsPage