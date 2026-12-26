local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local t = require(CorePackages.Packages.t)

local playerInterface = require(RobloxGui.Modules.Interfaces.playerInterface)

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local useLayoutValues = PlayerList.Common.useLayoutValues

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagHidePremiumIconography = SharedFlags.FFlagHidePremiumIconography
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local parent2 = parent.Parent
local FFlagPlayerListReduceRerenders = require(parent2.Flags.FFlagPlayerListReduceRerenders)
local FFlagPlayerListFoundationSubscriptionIcon = PlayerList.Flags.FFlagPlayerListFoundationSubscriptionIcon

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local function isFoundationImage(text: string?): boolean -- 2 equivalent calls inferred from this helper
	return text ~= nil and text ~= "" and text:match("^%w+://.*$") == nil
end

local PlayerIcon = Roact.PureComponent:extend("PlayerIcon")

PlayerIcon.validateProps = t.strictInterface({
	player = playerInterface,
	layoutOrder = t.optional(t.integer),
	isSmallTouchDevice = t.optional(t.boolean),

	playerIconInfo = t.strictInterface({
		isPlaceOwner = t.boolean,
		avatarIcon = t.optional(t.table),
		specialGroupIcon = t.optional(t.table),
	}),

	playerRelationship = t.strictInterface({
		isBlocked = t.boolean,
		friendStatus = t.enum(Enum.FriendStatus),
		isFollowing = t.boolean,
		isFollower = t.boolean,
	}),

	layoutValues = t.optional(t.table),
})

local function getSocialIconImage(props, playerRelationship) -- 1 equivalent call inferred from this helper
	local friendIcon = props.FriendIcons[playerRelationship.friendStatus]

	if playerRelationship.isBlocked then
		return props.BlockedIcon
	elseif friendIcon then
		return friendIcon
	end

	return nil
end

local function getIconImage(props, player, playerIconInfo, playerRelationship)
	local socialIconImage = getSocialIconImage(props, playerRelationship) -- inferred equivalent call
	if socialIconImage then
		return socialIconImage
	elseif playerIconInfo.isPlaceOwner then
		return props.PlaceOwnerIcon
	elseif props.CustomPlayerIcons[player.UserId] then
		return props.CustomPlayerIcons[player.UserId]
	elseif playerIconInfo.specialGroupIcon then
		return playerIconInfo.specialGroupIcon
	elseif playerRelationship.isFollowing then
		return props.FollowingIcon
	end

	local isPremium = player.MembershipType == Enum.MembershipType.Premium

	if FFlagEnableBlackbirdCheck then
		if game:GetEngineFeature("ReadHasRobloxSubscriptionLua") and player.HasRobloxSubscription then
			return props.SubscriptionIcon
		end

		if not FFlagHidePremiumIconography and isPremium then
			local membershipIcon = props.MembershipIcons[player.MembershipType]
			if membershipIcon then
				return membershipIcon
			end
		end
	elseif isPremium then
		local membershipIcon = props.MembershipIcons[player.MembershipType]
		if membershipIcon then
			return membershipIcon
		end
	end

	return ""
end

function PlayerIcon:render()
	return WithLayoutValues(function(props)
		props = self.props.layoutValues

		local image = self.props.playerIconInfo and self.props.playerIconInfo.avatarIcon
		if image == nil then
			image = props.DefaultThumbnail
		end

		if props.IsTenFoot then
			return Roact.createElement("ImageLabel", {
				LayoutOrder = self.props.layoutOrder or 1,
				Size = props.PlayerIconBackgroundSize,
				BackgroundTransparency = 1,
				Image = props.PlayerBackgroundImage,
			}, {
				Roact.createElement("ImageLabel", {
					Size = props.PlayerIconSize,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = image,
					BorderSizePixel = 0,
				}),
			})
		end
		if self.props.isSmallTouchDevice then
			local iconImage = getIconImage(
				props,
				self.props.player,
				self.props.playerIconInfo,
				self.props.playerRelationship
			)

			if
				FFlagCoreUiMigrateUIBloxToFoundation
				or FFlagPlayerListFoundationSubscriptionIcon
					and typeof(iconImage) == "table"
					and iconImage.isFoundationIcon
			then
				local v = if typeof(iconImage) == "table" then iconImage.name else iconImage

				if FFlagCoreUiMigrateUIBloxToFoundation then
					if typeof(iconImage) == "table" and iconImage.Image ~= nil then
						v = iconImage.Image
					end
					if not isFoundationImage(v) then -- inferred equivalent call
						local imageRect
						if typeof(iconImage) == "table" then
							imageRect = { offset = iconImage.ImageRectOffset, size = iconImage.ImageRectSize }
						end

						return Roact.createElement(Foundation.Image, {
							Image = v,
							imageRect = imageRect,
							Size = props.PlayerIconSizeMobile,
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, props.PlayerNamePaddingXMobile, 0.5, 0),
						})
					end
				end

				return Roact.createElement(Foundation.Icon, {
					name = v,
					size = Foundation.Enums.IconSize.Medium,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, props.PlayerNamePaddingXMobile, 0.5, 0),
				})
			end

			return Roact.createElement(ImageSetLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, props.PlayerNamePaddingXMobile, 0.5, 0),
				Size = props.PlayerIconSizeMobile,
				BackgroundTransparency = 1,
				Image = iconImage,
				BorderSizePixel = 0,
			})
		end

		local iconImage = getIconImage(
			props,
			self.props.player,
			self.props.playerIconInfo,
			self.props.playerRelationship
		)

		if
			FFlagCoreUiMigrateUIBloxToFoundation
			or FFlagPlayerListFoundationSubscriptionIcon and typeof(iconImage) == "table" and iconImage.isFoundationIcon
		then
			local v = if typeof(iconImage) == "table" then iconImage.name else iconImage

			if FFlagCoreUiMigrateUIBloxToFoundation then
				if typeof(iconImage) == "table" and iconImage.Image ~= nil then
					v = iconImage.Image
				end
				if not isFoundationImage(v) then -- inferred equivalent call
					local imageRect
					if typeof(iconImage) == "table" then
						imageRect = { offset = iconImage.ImageRectOffset, size = iconImage.ImageRectSize }
					end

					return Roact.createElement(Foundation.Image, {
						Image = v,
						imageRect = imageRect,
						Size = props.PlayerIconSize,
						LayoutOrder = self.props.layoutOrder,
					})
				end
			end

			return Roact.createElement(Foundation.Icon, {
				name = v,
				size = Foundation.Enums.IconSize.Small,
				LayoutOrder = self.props.layoutOrder,
			})
		end

		return Roact.createElement(ImageSetLabel, {
			LayoutOrder = self.props.layoutOrder,
			Size = props.PlayerIconSize,
			BackgroundTransparency = 1,
			Image = iconImage,
			BorderSizePixel = 0,
		})
	end)
end

local function mapStateToProps(props)
	return { isSmallTouchDevice = props.displayOptions.isSmallTouchDevice }
end

local function fn(p)
	local layoutValues = useLayoutValues()

	return React.createElement(
		PlayerIcon,
		Cryo.Dictionary.join(p, { layoutValues = layoutValues })
	)
end

if FFlagPlayerListReduceRerenders then
	return React.memo(RoactRodux.connect(mapStateToProps, nil)(fn))
end

return RoactRodux.connect(mapStateToProps, nil)(fn)