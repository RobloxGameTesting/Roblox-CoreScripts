local CorePackages = game:GetService("CorePackages")
local AvatarEditorService = game:GetService("AvatarEditorService")

local Promise = require(CorePackages.Packages.Promise)

return function(p)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return AvatarEditorService:GetBatchItemDetailsAsync(p, Enum.AvatarItemType.Asset)
		end)

		if success then
			local namesById = {}

			for _, v in ipairs(result) do
				namesById[v.Id] = v.Name
			end

			resolve(namesById)
		else
			reject()
		end
	end)
end