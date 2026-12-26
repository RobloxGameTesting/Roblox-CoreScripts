local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Constants = require(Package.Constants)
local AvatarViewport = require(Package.Components.AvatarViewport)
local GetHumanoidDescriptionFromCostumeId = require(Package.Thunks.GetHumanoidDescriptionFromCostumeId)

local GetFFlagDisplayCollectiblesIcon = require(Package.Flags.GetFFlagDisplayCollectiblesIcon)

local TryOnViewport = Roact.PureComponent:extend("TryOnViewport")

local function isPartOfBundleAndOffsale(assetInfo) -- 2 equivalent calls inferred from this helper
	return assetInfo and assetInfo.parentBundleId ~= nil and not assetInfo.isForSale or false
end

local function createDefaultHumanoidDescriptionAccessoryInfo(assetTypeId, assetId) -- 2 equivalent calls inferred from this helper
	return {
		AssetId = tonumber(assetId),
		Order = Constants.LayeredClothingOrder[assetTypeId],
		AccessoryType = Constants.AssetTypeIdToAccessoryTypeEnum[assetTypeId],
		IsLayered = Constants.LayeredAssetTypes[assetTypeId] ~= nil,
	}
end

function TryOnViewport:init()
	self.model = self.props.localPlayerModel
	self.model.HumanoidRootPart.Anchored = true
	self.humanoidDescriptions = {}
	self.humanoidDescriptionForLocalPlayer = self.model.Humanoid.HumanoidDescription
	self.state = { obtainedHumanoidDescriptions = {} }
end

function TryOnViewport:didMount()
	self.isMounted = true
end

function TryOnViewport:didUpdate(p)
	local assetInfo = self.props.assetInfo
	local bundles = self.props.bundles
	local tryingOnInfo = self.props.tryingOnInfo
	local tryingOnInfo2 = p.tryingOnInfo

	if tryingOnInfo ~= tryingOnInfo2 and tryingOnInfo.tryingOn and isPartOfBundleAndOffsale(assetInfo) then -- inferred equivalent call
		local parentBundleId = assetInfo.parentBundleId
		local costumeId = bundles[parentBundleId].costumeId

		if costumeId then
			self.props.getHumanoidDescriptionFromCostumeId(costumeId, function(humanoidDescription)
				if self and self.isMounted then
					self.humanoidDescriptions[costumeId] = humanoidDescription
					self:setState({
						obtainedHumanoidDescriptions = Cryo.Dictionary.join(self.state.obtainedHumanoidDescriptions, {
							[costumeId] = true,
						}),
					})
				end
			end)
		end
	end
end

function TryOnViewport:tryOnBundleWithoutCostumeId(parentBundleId, object)
	local accessoryTypeEnumSet = {}
	local set = {}
	local flag = false

	for _, assetId in pairs(self.props.bundles[parentBundleId].assetIds) do
		local asset = self.props.assets[assetId]
		local accessoryTypeEnum = Constants.AssetTypeIdToAccessoryTypeEnum[asset.assetTypeId]
		if accessoryTypeEnum then
			accessoryTypeEnumSet[accessoryTypeEnum] = true
			local key = Constants.AssetTypeToAssetCategory[asset.assetTypeId]
			if key then
				set[key] = true
			end
			flag = true
		end
	end

	local accessories = object:GetAccessories(true)
	local list = {}

	if flag then
		for _, accessory in pairs(accessories) do
			local key = Constants.AccessoryTypeEnumToAssetTypeId[accessory.AccessoryType]
			local key2 = Constants.AssetTypeToAssetCategory[key]
			local flag2 = not key2 or not set[key2]

			if not accessoryTypeEnumSet[accessory.AccessoryType] and flag2 then
				table.insert(list, accessory)
			end
		end
	end

	for _, assetId in pairs(self.props.bundles[parentBundleId].assetIds) do
		local asset = self.props.assets[assetId]
		if Constants.AssetTypeIdToAccessoryTypeEnum[asset.assetTypeId] then
			local defaultHumanoidDescriptionAccessoryInfo = createDefaultHumanoidDescriptionAccessoryInfo( -- inferred equivalent call
				asset.assetTypeId,
				assetId
			)
			table.insert(list, defaultHumanoidDescriptionAccessoryInfo)
		else
			object[Constants.AssetTypeIdStringToHumanoidDescriptionProp[asset.assetTypeId]] = assetId
		end
	end

	if flag then
		object:SetAccessories(list, true)
	end

	return object
end

function TryOnViewport:render()
	local assetInfo = self.props.assetInfo
	local bundles = self.props.bundles
	local tryingOnInfo = self.props.tryingOnInfo
	local clone = self.humanoidDescriptionForLocalPlayer:Clone()
	local visible = tryingOnInfo.tryingOn
	local setScrollingEnabled = self.props.setScrollingEnabled

	if tryingOnInfo and tryingOnInfo.tryingOn then
		if isPartOfBundleAndOffsale(assetInfo) then -- inferred equivalent call
			local parentBundleId = assetInfo.parentBundleId
			local costumeId = bundles[parentBundleId].costumeId

			if costumeId then
				local humanoidDescription = self.humanoidDescriptions[costumeId]
				visible = self.state.obtainedHumanoidDescriptions[costumeId] == true
				if humanoidDescription then
					for k, key in pairs(Constants.AssetTypeIdStringToHumanoidDescriptionProp) do
						if
							Constants.AssetTypeIdToAccessoryTypeEnum[k] == nil
							and tonumber(humanoidDescription[key])
							and tostring(humanoidDescription[key]) ~= "0"
						then
							clone[key] = humanoidDescription[key]
						end
					end

					local accessories = humanoidDescription:GetAccessories(true)
					clone:SetAccessories(accessories, true)
				end
			else
				clone = self:tryOnBundleWithoutCostumeId(parentBundleId, clone)
			end
		elseif Constants.AssetTypeIdToAccessoryTypeEnum[tryingOnInfo.assetTypeId] then
			local accessoryTypeEnum = Constants.AssetTypeIdToAccessoryTypeEnum[tryingOnInfo.assetTypeId]
			local accessories = clone:GetAccessories(true)
			local list = {}

			for _, accessory in pairs(accessories) do
				local key = Constants.AccessoryTypeEnumToAssetTypeId[accessory.AccessoryType]
				local entry = Constants.AssetTypeToAssetCategory[tryingOnInfo.assetTypeId]
				local entry2 = Constants.AssetTypeToAssetCategory[key]
				local flag = not entry or entry2 ~= entry

				if accessory.AccessoryType ~= accessoryTypeEnum and flag then
					table.insert(list, accessory)
				end
			end

			local defaultHumanoidDescriptionAccessoryInfo = createDefaultHumanoidDescriptionAccessoryInfo( -- inferred equivalent call
				tryingOnInfo.assetTypeId,
				tryingOnInfo.assetId
			)
			table.insert(list, defaultHumanoidDescriptionAccessoryInfo)
			clone:SetAccessories(list, true)
		else
			clone[Constants.AssetTypeIdStringToHumanoidDescriptionProp[tryingOnInfo.assetTypeId]] = tryingOnInfo.assetId
		end
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, GetFFlagDisplayCollectiblesIcon() and Constants.DetailsThumbnailFrameHeight or 300),
		LayoutOrder = 2,
		Visible = visible,
	}, {
		AvatarViewport = Roact.createElement(AvatarViewport, {
			size = UDim2.new(0.75, 0, 1, 0),
			position = UDim2.new(0.5, 0, 0.5, 0),
			humanoidDescription = clone,
			model = self.model,
			visible = true,
			backgroundTransparency = 1,
			setScrollingEnabled = setScrollingEnabled,
		}),
	})
end

function TryOnViewport:willUnmount()
	self.isMounted = false
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		assets = data.assets,
		assetInfo = data.assets[assetId],
		bundles = data.bundles,
		tryingOnInfo = data.tryingOnInfo,
	}
end, function(callback)
	return {
		getHumanoidDescriptionFromCostumeId = function(costumeId, fn)
			return callback(GetHumanoidDescriptionFromCostumeId(costumeId, fn))
		end,
	}
end)(TryOnViewport)