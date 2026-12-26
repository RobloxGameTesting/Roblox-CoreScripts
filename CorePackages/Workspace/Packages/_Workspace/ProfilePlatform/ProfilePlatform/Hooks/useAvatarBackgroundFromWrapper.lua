local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local insertServiceLoadAsset = require(ProfilePlatform.Utils.insertServiceLoadAsset)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)

local function parseAssetId(profileJsonComponent) -- 1 equivalent call inferred from this helper
	if profileJsonComponent == nil then
		return nil
	end
	local assetId = profileJsonComponent.assetId
	if type(assetId) == "number" and assetId > 0 then
		return assetId
	end
	if type(assetId) == "string" then
		local number = tonumber(assetId)
		if number and number > 0 then
			return number
		end
	end
	return nil
end

local function findInnerImageId(value)
	if type(value) == "table" then
		local imageId = value.ImageId
		if type(imageId) == "table" then
			local value2 = imageId.Value
			if type(value2) == "number" and value2 > 0 then
				return value2
			end
		end
		return nil
	end

	if typeof(value) ~= "Instance" then
		return nil
	end

	for _, descendant in ipairs(value:GetDescendants()) do
		local imageId = descendant:FindFirstChild("ImageId")
		if imageId ~= nil and (imageId:IsA("IntValue") or imageId:IsA("NumberValue")) then
			local value2 = imageId.Value
			if type(value2) == "number" and value2 > 0 then
				return value2
			end
		end
	end

	return nil
end

local function useAvatarBackgroundFromWrapper()
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.ProfileBackground)
	local assetId = parseAssetId(profileJsonComponent) -- inferred equivalent call

	local state, setState = React.useState(nil)

	React.useEffect(
		function()
			if assetId == nil then
				setState(nil)
				return nil
			end

			local flag = false
			task.spawn(function()
				local success, result = pcall(function()
					return insertServiceLoadAsset(assetId)
				end)

				if not success or flag or result == nil then
					return
				end

				local innerImageId = findInnerImageId(result)
				if flag then
					return
				end
				if innerImageId == nil then
					setState(nil)
					return
				end

				setState("rbxassetid://" .. tostring(innerImageId))
			end)

			return function()
				flag = true
			end
		end,
		{ assetId, setState }
	)

	return state
end

return useAvatarBackgroundFromWrapper