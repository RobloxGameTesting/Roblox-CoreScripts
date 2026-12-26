local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)

local MomentStatus = MomentsTypes.Enums.MomentStatus

local list = {
	{ placeId = 185655149, universeId = 8357232245 },
	{ placeId = 920587237, universeId = 245662005 },
	{ placeId = 6516141723, universeId = 2440500276 },
	{ placeId = 4924922222, universeId = 1685831367 },
}
local creatorIds = {
	9113446962, 1062804083, 10067664364, 11045762650, 3358829679, 2649867028, 7715672989, 3617978804,
	10378728341, 10790642201, 2539415890,
}

local list2 = {
	5608386285, 5608368298, 5670824523, 5608370112, 5608330602,
	5608310319, 5670809466, 5608327482, 5608304953, 5608281849,
}

local list3 = { 8508980527, 109251559, 78447821, 595029580, 394647606, 68073547, 3537138 }

local list4 = { 1848354536, 5410086218, 139180277700549, 139434270800490 }

local descriptions = {
	"first try, no way",
	"we actually cooked today",
	"had to clip this one",
	"caught it in 4k",
	"POV: the plan finally worked",
	"blink and you'll miss it",
	"best run i've had",
	"ok that was actually clean",
	"10/10 would run it back",
	"real ones were here",
	"the comeback nobody saw coming",
	"saving this forever",
	"certified moment fr",
	"me when it all comes together",
	"took way too many tries",
	"we move regardless",
	"outplayed and not sorry",
	"this one's going in the highlights",
	"trust the process they said",
	"peak gameplay right here",
}

local list5 = {
	"rbxasset://textures/ui/Moments/Reactions/thumbs-up-large.png",
	"rbxasset://textures/ui/Moments/Reactions/heart-large.png",
	"rbxasset://textures/ui/Moments/Reactions/laugh-joy-large.png",
	"rbxasset://textures/ui/Moments/Reactions/fire-large.png",
	"rbxasset://textures/ui/Moments/Reactions/crying-large.png",
	"rbxasset://textures/ui/Moments/Reactions/skull-large.png",
}

local function rngFor(seed: number): Random -- 1 equivalent call inferred from this helper
	return Random.new(seed * 2654435761 + 2026)
end

local function cycle(list, p: number) -- 4 equivalent calls inferred from this helper
	return list[(p - 1) % #list + 1]
end

local function makeMomentFeedItem(p: number)
	local result = rngFor(p) -- inferred equivalent call
	local number = result:NextNumber()
	local flag = p > 1 and number < 0.28

	local description = descriptions[result:NextInteger(1, #descriptions)]

	local item = list[result:NextInteger(1, #list)]
	local creatorId = creatorIds[result:NextInteger(1, #creatorIds)]

	local number2 = result:NextNumber()
	local startTime = result:NextInteger(0, 12)
	local v = #list4 > 0 and (flag or number2 < 0.45)

	local music = if v then { assetId = cycle(list4, p), startTime = startTime } else nil -- inferred equivalent call

	local number3 = result:NextNumber()
	local stickerOverlays
	if number3 < 0.6 then
		stickerOverlays = {
			{
				stickerURI = cycle(list5, p), -- inferred equivalent call
				position = UDim2.fromScale(result:NextNumber() * 0.6 + 0.2, result:NextNumber() * 0.5 + 0.25),
				stickerSize = result:NextInteger(50, 200),
				rotation = 0,
				scale = 1,
				zIndex = 1,
			},
		}
	end

	local assetId = if flag then cycle(list3, p) else cycle(list2, p) -- inferred equivalent call
	return {
		kind = "moment",
		moment = {
			assetId = assetId,
			creatorId = creatorId,
			isModerated = false,
			momentId = `mock-moment-{p}`,
			status = MomentStatus.Public,
			metadata = {
				assetTotalDuration = 10,
				captureType = if flag then Enum.CaptureType.Screenshot else Enum.CaptureType.Video,
				description = description,
				placeId = item.placeId,
				universeId = item.universeId,
				edits = {
					music = music,
					stickerOverlays = stickerOverlays,
				},
			},
			recommendationMetadata = {
				feedItemId = `mock-item-{p}`,
				tracingId = `mock-trace-{p}`,
				configName = "MaximizeJoins",
				locationId = "Trending",
			},
		},
	}
end

local function buildMomentFeedItems(p: number, p2: number)
	local momentFeedItems = {}
	for i = 0, p2 - 1 do
		table.insert(momentFeedItems, makeMomentFeedItem(p + i))
	end
	return momentFeedItems
end

return {
	makeMomentFeedItem = makeMomentFeedItem,
	buildMomentFeedItems = buildMomentFeedItems,
}