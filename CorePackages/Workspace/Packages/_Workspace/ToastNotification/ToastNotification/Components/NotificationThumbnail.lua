local Package = script.Parent.Parent

local context = Package.context
local dependencies = require(Package.dependencies)
local imagePile = dependencies.AppBlox.ImagePile
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local LoadableImage = UIBlox.App.Loading.LoadableImage
local useStyle = UIBlox.Core.Style.useStyle
local kind = require(Package.type)
local getRbxthumbWithTypeSizeAndOptions = dependencies.getRbxthumbWithTypeSizeAndOptions
local UserLibConstants = dependencies.UserLibConstants

local parent = Package.Parent
local NotificationsCommon = require(parent.NotificationsCommon)
local constants = NotificationsCommon.constants
local SharedFlags = require(parent.SharedFlags)

local utils = Package.utils
local toastNotificationHelper = require(utils.toastNotificationHelper)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local iconsgraphiclogomarkgradient_xlarge = Images["icons/graphic/logomark-gradient_xlarge"]
local iconscommonsafety = Images["icons/common/safety"]
local GetFFlagEnableToastIconSupport = SharedFlags.GetFFlagEnableToastIconSupport

local FFlagNotificationThumbnailUseProfileFrameThumbnail = NotificationsCommon.FFlagNotificationThumbnailUseProfileFrameThumbnail

local useNotificationCardState = require(context.useNotificationCardState)

local function fn(idType)
	if idType == kind.SENDERThumbnailTypeEnum.Game then
		return UserLibConstants.RbxthumbTypes.GameIcon
	elseif idType == kind.SENDERThumbnailTypeEnum.User then
		return UserLibConstants.RbxthumbTypes.AvatarHeadShot
	elseif idType == kind.SENDERThumbnailTypeEnum.Group then
		return UserLibConstants.RbxthumbTypes.GroupIcon
	elseif idType == kind.SENDERThumbnailTypeEnum.Asset then
		return UserLibConstants.RbxthumbTypes.Asset
	elseif idType == kind.SENDERThumbnailTypeEnum.Bundle then
		return UserLibConstants.RbxthumbTypes.BundleThumbnail
	end

	return UserLibConstants.RbxthumbTypes.GameIcon
end

local fn2 = if toastNotificationHelper.isUserThumbnail
	then toastNotificationHelper.isUserThumbnail
	else function(p): boolean
		return p.idType == kind.SENDERThumbnailTypeEnum.User
	end

local function NotificationThumbnail()
	local notificationCardState = useNotificationCardState("thumbnail")
	if notificationCardState == nil or #notificationCardState == 0 then
		return nil
	end

	local style = useStyle()
	local rbxthumbsById = {}
	local flag = false
	for _, state in ipairs(notificationCardState) do
		if not fn2(state) then
			flag = true
		end
		rbxthumbsById[tostring(state.id)] = if FFlagNotificationThumbnailUseProfileFrameThumbnail
			then getRbxthumbWithTypeSizeAndOptions(
				state.id,
				fn(state.idType),
				150,
				nil,
				nil,
				fn2(state)
			)
			else getRbxthumbWithTypeSizeAndOptions(state.id, fn(state.idType), 150)
	end
	local images = {}

	if GetFFlagEnableToastIconSupport() then
		local entry = notificationCardState[1]

		if entry.idType == kind.SENDERThumbnailTypeEnum.Icon then
			if entry.id == constants.SafetyThumbnailId then
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					BorderSizePixel = 0,
				}, {
					Icon = React.createElement(ImageSetLabel, {
						Size = UDim2.fromScale(1, 1),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						LayoutOrder = 1,
						Image = iconscommonsafety,
						BackgroundTransparency = 1,
						ImageColor3 = style.Theme.IconDefault.Color,
					}),
				})
			end

			return React.createElement("Frame", {
				BackgroundTransparency = 0,
				Size = UDim2.fromScale(1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BackgroundColor3 = style.Tokens.Color.Extended.Black.Black_100.Color3,
				BorderSizePixel = 0,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				Icon = React.createElement(ImageSetLabel, {
					Size = UDim2.fromScale(0.8, 0.8),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					LayoutOrder = 1,
					Image = iconsgraphiclogomarkgradient_xlarge,
					BackgroundTransparency = 1,
				}),
			})
		end
	end

	if not flag then
		for _, image in rbxthumbsById do
			table.insert(images, { Image = image, BackgroundColor3 = Color3.fromRGB(101, 102, 104) })
		end
		return React.createElement(imagePile, {
			images = images,
			imageBorderColor = style.Theme.BackgroundUIDefault.Color,
			imageBorderThickness = if #images > 1 then 2 else 0,
		})
	end

	local entry = notificationCardState[1]
	if entry == nil then
		return nil
	end

	local rbxthumb
	if FFlagNotificationThumbnailUseProfileFrameThumbnail then
		rbxthumb = getRbxthumbWithTypeSizeAndOptions(
			entry.id,
			fn(entry.idType),
			150,
			nil,
			nil,
			fn2(entry)
		)
	else
		rbxthumb = getRbxthumbWithTypeSizeAndOptions(entry.id, fn(entry.idType), 150)
	end
	local udim = UDim.new(0.5, 0)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BorderSizePixel = 0,
	}, {
		Thumbnail = React.createElement(LoadableImage, {
			BackgroundTransparency = 1,
			Image = rbxthumb,
			Size = UDim2.fromScale(1, 1),
			cornerRadius = if fn2(entry) then udim else UDim.new(0, 8),
			showFailedStateWhenLoadingFailed = true,
			useShimmerAnimationWhileLoading = true,
			ZIndex = 1,
		}),
	})
end

return NotificationThumbnail