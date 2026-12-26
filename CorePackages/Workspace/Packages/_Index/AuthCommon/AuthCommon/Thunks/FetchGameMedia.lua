local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)

local GetGameMedia = require(AuthCommon.Http.Requests.GetGameMedia)

function FetchGameMedia(p, value: string)
	assert(typeof(value) == "string", "universeId must be a string")
	assert(#value > 0, "universeId must be a non-empty string")

	return GetGameMedia(p, value):andThen(function(p)
		if p and p.responseBody then
			local data = p.responseBody.data
			if data == nil then
				return Promise.reject()
			end

			local list = {}
			for _, v in ipairs(data) do
				local v2 = {
					id = v.id,
					assetTypeId = v.assetTypeId,
					imageId = v.imageId,
				}
				table.insert(list, v2)
			end
			return Promise.resolve(list)
		end
		return Promise.reject()
	end)
end

return FetchGameMedia