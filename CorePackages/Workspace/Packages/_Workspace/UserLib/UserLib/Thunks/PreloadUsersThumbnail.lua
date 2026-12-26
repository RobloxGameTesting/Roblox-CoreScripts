local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local Cryo = require(parent.Cryo)

local promiseUtilities = require(parent.AppCommonLib).Utils.PromiseUtilities
local Utils = require(UserLib.Utils)

local Promise = require(parent.Promise)

local Constants = require(UserLib.Utils.Constants)
local getRbxthumbWithTypeSizeAndOptions = require(UserLib.Utils).getRbxthumbWithTypeSizeAndOptions

local function subdivideEntries(list, step)
	local ranges = {}
	for i = 1, #list, step do
		local range = Cryo.List.getRange(list, i, i + step - 1)
		table.insert(ranges, range)
	end
	return ranges
end

local function makePreloadAsyncPromise(items, items2, p) -- 1 equivalent call inferred from this helper
	local promise = Promise.new(function(resolve, _)
		local rbxthumbs = {}
		local dict = {}
		for _, item in items do
			dict[item] = {}
			for _, item2 in items2 do
				dict[item][item2.thumbnailType] = dict[item][item2.thumbnailType] or {}
				local entry = Constants.RbxThumbnailSizeToNumberSize[item2.thumbnailSize]

				local entry2 = Constants.RbxAvatarThumbnailTypeFromEnumToRbxthumbType[item2.thumbnailType]
				local rbxthumb = getRbxthumbWithTypeSizeAndOptions(item, entry2, entry)
				dict[item][item2.thumbnailType][item2.thumbnailSize] = rbxthumb
				table.insert(rbxthumbs, rbxthumb)
			end
		end

		(p or game:GetService("ContentProvider")):PreloadAsync(rbxthumbs)

		resolve()
	end)

	return promise
end

return function(list, items, p)
	return function(_)
		local preloadAsyncPromises = {}

		local ranges = subdivideEntries(list, 100)

		for _, range in pairs(ranges) do
			local preloadAsyncPromise = makePreloadAsyncPromise(range, items, p) -- inferred equivalent call
			table.insert(preloadAsyncPromises, preloadAsyncPromise)
		end
		return promiseUtilities.Batch(preloadAsyncPromises)
	end
end