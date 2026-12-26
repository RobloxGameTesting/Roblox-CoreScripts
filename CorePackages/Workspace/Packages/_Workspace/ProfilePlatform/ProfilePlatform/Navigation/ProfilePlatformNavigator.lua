local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Enums = require(ProfilePlatform.Common.Enums)
local SetAlias = require(parent.SetAlias)
local ProfileContextualMenu = require(ProfilePlatform.Components.ProfileContextualMenu)
local EditProfileLanding = require(parent.EditProfile.EditProfileLanding)
local EditDisplayNameErrorModal = require(parent.EditProfile.EditDisplayNameErrorModal)
local UsernameInsufficientFundsModal = require(parent.EditProfile.UsernameInsufficientFundsModal)
local EditProfileEnums = require(parent.EditProfile.Enums)
local ProfilePlatformViewAdaptor = require(ProfilePlatform.Components.ProfilePlatformViewAdaptor)
local SetAliasModal = SetAlias.SetAliasModal
local EditProfileScreenViewAdapter = require(parent.EditProfile.EditProfileScreenViewAdapter)
local EditProfileToastScreen = require(parent.EditProfile.EditProfileToastScreen)
local EditProfileBackgroundContainer = require(ProfilePlatform.Components.EditProfileBackgroundContainer)
local CommunityVerificationModal = require(ProfilePlatform.Components.CommunityVerificationModal)
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader

local CommunityVerificationModalRoute
if FFlagEnableGroupHeader then
	CommunityVerificationModalRoute = require(ProfilePlatform.Components.CommunityVerificationModal.CommunityVerificationModalRoute)
end

local InspectAvatarSheetContainer = require(ProfilePlatform.Components.InspectAvatar.InspectAvatarSheetContainer)
local PurchaseConfirmationModal = require(ProfilePlatform.Components.InspectAvatar.PurchaseConfirmationModal)
local InsufficientRobuxDialog = require(ProfilePlatform.Components.InspectAvatar.InsufficientRobuxDialog)
local MomentsGridPage = require(ProfilePlatform.Components.Moments.MomentsGridPage)
local MomentsFeedPage = require(ProfilePlatform.Components.Moments.MomentsFeedPage)
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy
local FFlagProfilePlatformEnableMoments = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableMoments)

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local FFlagEditProfileBackgroundEnabled = require(parent.SharedFlags).FFlagEditProfileBackgroundEnabled
local FFlagEnableCommunityVerificationModal = require(ProfilePlatform.Flags.FFlagEnableCommunityVerificationModal)
local FFlagEditProfileImageV2Enabled = require(parent.SharedFlags).FFlagEditProfileImageV2Enabled
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagAXHideBottomNavForEditProfileImage = require(parent.SharedFlags).FFlagAXHideBottomNavForEditProfileImage
local FFlagEnableBottomNavOnMarketplace = require(parent.SharedFlags).FFlagEnableBottomNavOnMarketplace
local FFlagAXSaveManagerOutsideAX = require(parent.SharedFlags).FFlagAXSaveManagerOutsideAX

local navigationOptions = {
	overlayEnabled = true,
	overlayTransparency = 0.5,
	absorbInput = true,
}

local v = {
	overlayEnabled = false,
	absorbInput = true,
	renderUnderlyingPage = true,
}

local function makeFullBleedNavigationOptions(options, p) -- 3 equivalent calls inferred from this helper
	local v2 = p or v
	return function(p)
		if p.navigation.getParam("fullBleed") then
			return v2
		end
		return options
	end
end

local function LazyEditProfileImageContainer(props)
	local EditProfileImageContainer = require(ProfilePlatform.Components.EditProfileImage.EditProfileImageContainer)
	return React.createElement(EditProfileImageContainer, props)
end

local list = {
	{ [Enums.Screens.ProfileMain] = ProfilePlatformViewAdaptor },
	{
		[Enums.Screens.EditProfilePage] = {
			screen = EditProfileLanding,
			navigationOptions =
				if FFlagAXEnableProfileTab then makeFullBleedNavigationOptions(navigationOptions) else navigationOptions, -- inferred equivalent call
		},
	},

	{
		[Enums.Screens.EditDisplayNameErrorModal] = {
			screen = EditDisplayNameErrorModal,
			navigationOptions = navigationOptions,
		},
	},
	{
		[Enums.Screens.UsernameInsufficientFundsModal] = {
			screen = UsernameInsufficientFundsModal,
			navigationOptions = navigationOptions,
		},
	},
	{
		[Enums.Screens.SetAliasModal] = {
			screen = SetAliasModal,
			navigationOptions = navigationOptions,
		},
	},
	{
		[Enums.Screens.ContextualMenu] = {
			screen = ProfileContextualMenu,
			navigationOptions = {
				overlayEnabled = true,
				overlayTransparency = 1,
				absorbInput = false,
			},
		},
	},
}

if FFlagEnableCommunityVerificationModal then
	table.insert(list, {
		[Enums.Screens.CommunityVerificationModal] = {
			screen = if FFlagEnableGroupHeader then CommunityVerificationModalRoute else CommunityVerificationModal,
			navigationOptions = navigationOptions,
		},
	})
end

if FFlagEditProfileBackgroundEnabled then
	table.insert(list, {
		[Enums.Screens.EditProfileBackground] = {
			screen = EditProfileBackgroundContainer,
			navigationOptions = {
				overlayEnabled = false,
				absorbInput = true,
				renderUnderlyingPage = true,
			},
		},
	})
end

table.insert(list, {
	[EditProfileEnums.Screens.EditProfileSubScreen] = {
		screen = EditProfileScreenViewAdapter,
		navigationOptions = if FFlagAXEnableProfileTab
			then makeFullBleedNavigationOptions({ -- inferred equivalent call
				overlayEnabled = true,
				overlayTransparency = 0.5,
				absorbInput = false,
			})
			else {
				overlayEnabled = true,
				overlayTransparency = 0.5,
				absorbInput = false,
			},
	},
})

table.insert(list, {
	[EditProfileEnums.Screens.EditProfileToast] = {
		screen = EditProfileToastScreen,
		navigationOptions = {
			overlayEnabled = true,
			overlayTransparency = 1,
			absorbInput = false,
		},
	},
})

if FFlagEditProfileImageV2Enabled then
	local tabBarVisible
	if FFlagAXHideBottomNavForEditProfileImage and FFlagEnableBottomNavOnMarketplace then
		tabBarVisible = false
	end

	local v2 = {
		overlayEnabled = true,
		overlayTransparency = 1,
		absorbInput = true,
		tabBarVisible = tabBarVisible,
	}
	local v3 = {
		overlayEnabled = false,
		absorbInput = true,
		renderUnderlyingPage = true,
		tabBarVisible = tabBarVisible,
	}
	table.insert(list, {
		[EditProfileEnums.Screens.EditProfileImageProfilePlatform] = {
			screen = LazyEditProfileImageContainer,
			params = if FFlagAXSaveManagerOutsideAX then { runAvatarSaveManager = true } else nil,
			navigationOptions = if FFlagAXEnableProfileTab then makeFullBleedNavigationOptions(v2, v3) else v2, -- inferred equivalent call
		},
	})
end

if FFlagSocialEnableProfileInspectAndBuy then
	table.insert(list, {
		[Enums.Screens.InspectAvatarSheet] = {
			screen = InspectAvatarSheetContainer,
			navigationOptions = {
				overlayEnabled = true,
				overlayTransparency = 1,
				absorbInput = true,
			},
		},
	})
	table.insert(list, {
		[Enums.Screens.PurchaseConfirmationModal] = {
			screen = PurchaseConfirmationModal,
			navigationOptions = navigationOptions,
		},
	})
	table.insert(list, {
		[Enums.Screens.InsufficientRobuxDialog] = {
			screen = InsufficientRobuxDialog,
			navigationOptions = navigationOptions,
		},
	})
end

if FFlagProfilePlatformEnableMoments then
	table.insert(list, {
		[Enums.Screens.MomentsAll] = {
			screen = MomentsGridPage,
			navigationOptions = {
				overlayEnabled = false,
				absorbInput = true,
				renderUnderlyingPage = true,
			},
		},
	})
	table.insert(list, {
		[Enums.Screens.MomentsFeed] = {
			screen = MomentsFeedPage,
			navigationOptions = {
				overlayEnabled = false,
				absorbInput = true,
			},
		},
	})
end

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(list, {
	defaultNavigationOptions = {
		overlayEnabled = true,
		absorbInput = true,
		overlayTransparency = 1,
		disableBackButton = true,
	},
	mode = RoactNavigation.StackPresentationStyle.Overlay,
})

return robloxStackNavigator