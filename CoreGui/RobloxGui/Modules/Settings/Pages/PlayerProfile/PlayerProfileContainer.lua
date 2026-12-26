local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Foundation = require(CorePackages.Packages.Foundation)
local View = Foundation.View

local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local RoactAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).RoactAppPolicy
local AppFeaturePolicies = require(CorePackages.Workspace.Packages.UniversalAppPolicy).AppFeaturePolicies
local ChatPolicies = require(CorePackages.Workspace.Packages.SocialPolicies).ChatPolicies
local AvatarPolicies = require(CorePackages.Workspace.Packages.AvatarPolicies).AvatarPolicies
local SharePolicies = require(CorePackages.Workspace.Packages.SocialPolicies).SharePolicies
local ShareTargetGamePolicies = require(CorePackages.Workspace.Packages.SocialPolicies).ShareTargetGamePolicies
local Enums = require(CorePackages.Workspace.Packages.ProfilePlatform.Enums)
local installReducer = require(CorePackages.Workspace.Packages.ProfilePlatform.installReducer)

local Constants = require(CorePackages.Workspace.Packages.ProfilePlatform.Constants)
local ProfileTypes = Enums.ProfileTypes
local ProfileWrapperContext = require(CorePackages.Workspace.Packages.ProfilePlatform.ProfileWrapperContext)

local PlayerProfile = require(script.Parent.PlayerProfile)

local function createStore(options)
	local combinedReducers = Rodux.combineReducers({ [Constants.RODUX_KEY] = installReducer() })
	return Rodux.Store.new(combinedReducers, options or {}, { Rodux.thunkMiddleware })
end

local function PlayerProfileContainer(props)
	local ref = React.useRef(nil)

	return React.createElement(RoactAppPolicy.Provider, {
		policy = {
			AppFeaturePolicies,
			ChatPolicies,
			AvatarPolicies,
			SharePolicies,
			ShareTargetGamePolicies,
		},
	}, {
		ProfileWrapperProvider = React.createElement(ProfileWrapperContext.Provider, {
			value = {
				profileId = tostring(props.userId),
				profileType = ProfileTypes.User,
				sourceInfo = {
					source = Enums.Sources.InExperienceProfile,
					contextualInfoType = "",
				},
				navigateTo = {
					qRCodePage = function() end,
					previousView = function(_: boolean) end,
					itemDetails = function(_) end,
					itemOrBundleDetails = function(_, _) end,
					catalogSearch = function(_) end,
					tryOnItem = function(_: string, _: string, _: string?, _: string?) end,
					inspectAvatar = props.inspectAvatar,
					editUsername = function() end,
					openLeaveRobloxAlertUIBlox = function(_) end,
					closeLeaveRobloxAlert = function() end,
				},
				externalAnalytics = { catalogAnalytics = {} },
			},
		}, {
			CoreScriptsRootProvider = React.createElement(CoreScriptsRootProvider, {}, {
				RoduxStore = React.createElement(RoactRodux.StoreProvider, { store = createStore() }, {
					ResponsiveProvider = React.createElement(Responsive.ContainerRef.Provider, {
						value = ref,
					}, {
						PlayerProfileContainer = React.createElement(View, {
							tag = "size-full",
							ref = ref,
						}, {
							PlayerProfile = React.createElement(PlayerProfile, {
								userId = props.userId,
								closePage = props.closePage,
							}),
						}),
					}),
				}),
			}),
		}),
	})
end

return PlayerProfileContainer