local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local DataHydration = require(parent.DataHydration)
local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local Types = require(ProfilePlatform.Components.ProfileTemplateSection.Types)

local function toBadgeInfo(data) -- 1 equivalent call inferred from this helper
	return {
		id = data.id,
		displayName = data.displayName,
		displayDescription = data.displayDescription,
		displayIconImageId = data.displayIconImageId,
	}
end

local function fetchBadgeInfo(badge_id: string) -- 1 equivalent call inferred from this helper
	return HttpClient.asPromise(HttpClient.fetch({
		method = "GET",
		url = `{Http.Url.BADGES_URL}v1/badges/{badge_id}`,
		analyticsKey = "badges.get",
		decode = toBadgeInfo,
	}))
end

local function fetchOwnerBadges(p: string)
	return HttpClient.asPromise(HttpClient.fetch({
		method = "GET",
		url = `{Http.Url.BADGES_URL}v1/users/{p}/badges?sortOrder=Desc&limit=10`,
		analyticsKey = "badges.users.get",
		decode = function(p)
			local badgeInfosById = {}
			for _, data in p.data do
				badgeInfosById[tostring(data.id)] = toBadgeInfo(data) -- inferred equivalent call
			end
			return badgeInfosById
		end,
	}))
end

local function getInputData(input)
	local badges = if typeof(input) == "table" then input.badges else nil
	if typeof(badges) ~= "table" or #badges == 0 then
		return nil
	end

	local badges2 = {}
	for _, badge_id in badges do
		table.insert(badges2, { badge_id = tostring(badge_id) })
	end

	return { badges = badges2 }
end

local function loadData(p, p2: string)
	local badgeInfoStore = DataHydration.Badges.getBadgeInfoStore(false)
	local badge_ids = {}
	for _, badge in p.badges do
		if not badgeInfoStore.getBadgeInfo(badge.badge_id).data(false) then
			table.insert(badge_ids, badge.badge_id)
		end
	end
	if #badge_ids == 0 then
		return
	end

	fetchOwnerBadges(p2)
		:catch(function()
			return {}
		end)
		:andThen(function(by_badge_id)
			local by_badge_id2 = {}
			for _, badge_id in badge_ids do
				if by_badge_id[badge_id] then
					by_badge_id2[badge_id] = by_badge_id[badge_id]
				else
					fetchBadgeInfo(badge_id):andThen(function(p) -- inferred equivalent call
						badgeInfoStore.updateBadges({ [badge_id] = p })
					end)
						:catch(function() end)
				end
			end
			if next(by_badge_id2) then
				badgeInfoStore.updateBadges(by_badge_id2)
			end
		end)
end

return {
	robloxComponentType = "ProfileBadgesCarousel",
	getInputData = getInputData,
	loadData = loadData,
}