local EditProfile = script:FindFirstAncestor("EditProfile")
local HttpService = game:GetService("HttpService")
local EditSocialLinksModal = require(script.Parent.EditSocialLinksModal)
local parent = EditProfile.Parent
local React = require(parent.React)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue
local SocialLinksNetworking = require(EditProfile.Networking.SocialLinksNetworking)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useNavigation = require(parent.Navigation).useNavigation
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local FFlagProfileEnableSocialNetworksUsernames = require(parent.SharedFlags).FFlagProfileEnableSocialNetworksUsernames

local function EditSocialLinksModalContainer()
	local dispatch = useDispatch()
	local userId = useLocalUserId()
	local navigation = useNavigation()

	local result = useSelector(function(p)
		return getDeepValue(p, "Profile.SocialLinks.selfSocialLinks")
	end)

	local function cancelOnActivated() -- 1 equivalent call inferred from this helper
		navigation.goBack()
	end

	local function openEditSocialNetworksErrorModal(errorCode)
		local v = {
			name = AppPage.EditSocialNetworksError,
			extraProps = { errorCode = errorCode },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end

	local function saveSocialLinks(
		promotionChannelsVisibilityPrivacy: string,
		facebook: string,
		twitter: string,
		youtube: string,
		twitch: string,
		guilded: string
	)
		return dispatch(SocialLinksNetworking.SetSocialLinks.API({
			promotionChannelsVisibilityPrivacy = promotionChannelsVisibilityPrivacy,
			facebook = facebook,
			twitter = twitter,
			youtube = youtube,
			twitch = twitch,
			guilded = guilded,
		}))
			:andThen(function(_)
				dispatch(SocialLinksNetworking.GetSelfSocialLinks.API({ alwaysReturnUrls = false, filterLink = false })):catch(
					function(_) end
				)
				dispatch(SocialLinksNetworking.GetSocialLinks.API({
					userId = userId,
					alwaysReturnUrls = true,
					filterLink = true,
				}))
					:andThen(function(_)
						if FFlagProfileEnableSocialNetworksUsernames then
							dispatch(SocialLinksNetworking.GetSocialLinks.API({
								userId = userId,
								alwaysReturnUrls = false,
								filterLink = true,
							}))
						end
					end)
					:catch(function(_) end)
				cancelOnActivated() -- inferred equivalent call
			end)
			:catch(function(err)
				local success, result = pcall(function()
					return HttpService:JSONDecode(err.Body)
				end)
				local code = -1
				if success then
					code = result and result.errors and result.errors[1] and result.errors[1].code or -1
				end
				openEditSocialNetworksErrorModal(code)
			end)
	end

	return React.createElement(EditSocialLinksModal, {
		socialNetworksVisbility = result.visibility,
		socialNetworks = result.socialLinks,
		cancelOnActivated = cancelOnActivated,
		saveOnActivated = saveSocialLinks,
	})
end

return EditSocialLinksModalContainer