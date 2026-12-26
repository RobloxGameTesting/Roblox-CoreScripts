local parent = script.Parent.Parent

local CoreGui = game:GetService("CoreGui")

local Constants = require(parent.Constants)
local defineFastFlag = game:DefineFastFlag("CapturesRecursiveCoreUIRemoval", false)

return function()
	local list = {}

	local function shouldRemoveUI(instance): boolean -- 3 equivalent calls inferred from this helper
		if not instance:IsA("LayerCollector") then
			return false
		end

		if instance:IsA("BillboardGui") then
			return false
		end

		if not instance.Enabled then
			return false
		end

		if instance.Name == Constants.OverlayName then
			return false
		end

		return true
	end

	if defineFastFlag then
		local function searchInstance(instance)
			if not instance:IsA("Folder") and not instance:IsA("CoreGui") then
				if shouldRemoveUI(instance) then -- inferred equivalent call
					instance.Enabled = false
					table.insert(list, instance)
				end
				return
			end

			for _, child in instance:GetChildren() do
				searchInstance(child)
			end
		end

		searchInstance(CoreGui)
	else
		for _, folder in CoreGui:GetChildren() do
			if folder:IsA("Folder") then
				for _, child in folder:GetChildren() do
					if shouldRemoveUI(child) then -- inferred equivalent call
						child.Enabled = false
						table.insert(list, child)
					end
				end
			end

			if shouldRemoveUI(folder) then -- inferred equivalent call
				folder.Enabled = false
				table.insert(list, folder)
			end
		end
	end

	local function restoreCoreUI()
		for _, item in list do
			item.Enabled = true
		end
	end

	return restoreCoreUI
end