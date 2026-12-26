local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local defineFastFlag = game:DefineFastFlag("RemoveDuplicatesPlaceMediaAssets", false)

return function(callback, p: string)
	local text = string.format("%sv2/games/%s/media", Url.GAME_URL, p)
	local imageIds = {}
	local imageIdSet = {}

	return callback(text, "GET")
		:andThen(function(p)
			if p and p.responseBody and p.responseBody.data then
				for _, v in ipairs(p.responseBody.data) do
					if v.imageId then
						if defineFastFlag then
							local imageId = tostring(v.imageId)
							if not imageIdSet[imageId] then
								imageIdSet[imageId] = true
								table.insert(imageIds, imageId)
							end
						else
							table.insert(imageIds, tostring(v.imageId))
						end
					end
				end
			end
		end)
		:finally(function()
			return Promise.resolve(imageIds)
		end)
end