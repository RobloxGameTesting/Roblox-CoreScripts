local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local Promise = require(CorePackages.Packages.Promise)

local RobloxGui = CoreGui.RobloxGui
local GetFIntCanHideGuiGroupId = require(RobloxGui.Modules.Flags.GetFIntCanHideGuiGroupId)

return function(_, object, _)
	return Promise.new(function(resolve, reject)
		if not game:GetEngineFeature("GuiHidingApiSupport") then
			resolve(false)
			return
		end

		if not object then
			reject("Invalid local player")
			return
		end

		local isInGroupAsync = false
		local success, result = pcall(function()
			local fIntCanHideGuiGroupId = GetFIntCanHideGuiGroupId()
			isInGroupAsync = object:IsInGroupAsync(fIntCanHideGuiGroupId)
		end)

		if success then
			resolve(isInGroupAsync)
		else
			reject(result)
		end
	end)
end