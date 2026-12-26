local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local promiseUtilities = require(parent.AppCommonLib).Utils.PromiseUtilities
local FetchSubdividedThumbnails = require(script.Parent.FetchSubdividedThumbnails)

local PerformFetch = require(Http.PerformFetch)

local function convertToId(targetId): string -- 1 equivalent call inferred from this helper
	return tostring(targetId)
end

local ApiFetchThumbnails = {}

local function keyMapper(data) -- 1 equivalent call inferred from this helper
	local targetId = data.targetId
	local text = data.iconSize and "." .. data.iconSize or ""
	local text2 = data.requestName and "." .. data.requestName or ""
	return "luaapp.thumbnails." .. convertToId(targetId) .. text .. text2 -- inferred equivalent call
end

ApiFetchThumbnails.KeyMapper = keyMapper

local function subdivideIdsArray(list, step)
	local ranges = {}
	for i = 1, #list, step do
		local range = Cryo.List.getRange(list, i, i + step - 1)
		table.insert(ranges, range)
	end
	return ranges
end

function ApiFetchThumbnails.Fetch(p, targetIds, value: string?, requestName, p2, p3, object)
	local iconSize = value or "150x150"
	ArgCheck.isType(targetIds, "table", "targetIds")
	ArgCheck.isType(requestName, "string", "requestName")
	ArgCheck.isNonNegativeNumber(#targetIds, "targetIds count")

	local list = {}
	local list2 = {}

	for _, targetId in pairs(targetIds) do
		table.insert(list, {
			targetId = targetId,
			iconSize = iconSize,
			requestName = requestName,
		})
	end
	local ranges = subdivideIdsArray(list, 100)
	for _, range in ipairs(ranges) do
		table.insert(
			list2,
			object:dispatch(FetchSubdividedThumbnails.Fetch(
				p,
				range,
				keyMapper,
				requestName,
				p2,
				p3
			))
		)
	end

	return promiseUtilities.Batch(list2)
end

function ApiFetchThumbnails.GetFetchingStatus(p, targetId, iconSize, requestName)
	return PerformFetch.GetStatus(
		p,
		keyMapper({ targetId = targetId, requestName = requestName, iconSize = iconSize }) -- inferred equivalent call
	)
end

return ApiFetchThumbnails