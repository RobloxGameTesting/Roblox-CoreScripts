local Badges = script:FindFirstAncestor("Badges")
local parent = Badges.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getBadgesSeeAllPageKey = require(Badges.BadgesSeeAllPage.getBadgesSeeAllPageKey)

local function fetchBadgesSeeAllPageIfNeeded(universe_id: string, loadTimer, flag: boolean?)
	local badgesSeeAllPageKey = getBadgesSeeAllPageKey(universe_id)

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local badges_see_all = ServiceContractsProto.apppageplatform.badges.badges_see_all
	local getBadgesSeeAllPostUrl = require(Badges.BadgesSeeAllPage.getBadgesSeeAllPostUrl)
	local BadgesSeeAllPageConstants = require(Badges.BadgesSeeAllPage.BadgesSeeAllPageConstants)
	local sduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
	local sduiCapabilities = SduiSharedUtilities.SduiCapabilities
	local badgesSeeAllPostUrl = getBadgesSeeAllPostUrl()
	local pageEntryFormat = ServiceContractsProto.apppageplatform.shared.page_entry_content.PageEntryFormat

	local function buildBody(kind: string?)
		local badgesSeeAllRequest = badges_see_all.BadgesSeeAllRequest.new({
			universe_id = tonumber(universe_id),
			cursor = if kind and kind ~= "" then kind else nil,
			page_size = BadgesSeeAllPageConstants.RequestPageSize,
			page_entry_format = pageEntryFormat.toNumber("PAGE_ENTRY_FORMAT_UNIVERSAL"),
			client_capabilities = sduiCapabilities.buildClientCapabilities(),
		})
		return badgesSeeAllRequest
	end

	local function nextCursor(p) -- 2 equivalent calls inferred from this helper
		local next_cursor = p and p.pagination and p.pagination.next_cursor
		if next_cursor and next_cursor ~= "" then
			return next_cursor
		end
		return nil
	end

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = badgesSeeAllPostUrl,
		surfaceKey = AppPage.BadgesSeeAll,
		configKey = badgesSeeAllPageKey,
		loadTimer = loadTimer,
		apiProto = badges_see_all.BadgesSeeAllV2Response,
		postConfig = {
			contentType = sduiApiStorePostConfigContentType.Proto,
			protoMessage = badges_see_all.BadgesSeeAllRequest,
			body = buildBody(nil),
		},
		buildNextPageUrl = function(p)
			if nextCursor(p) then -- inferred equivalent call
				return badgesSeeAllPostUrl
			end
			return nil
		end,
		buildNextPagePostBody = function(p)
			local cursor = nextCursor(p) -- inferred equivalent call
			return if cursor then buildBody(cursor) else nil
		end,
	}, flag)
	return badgesSeeAllPostUrl
end
return fetchBadgesSeeAllPageIfNeeded