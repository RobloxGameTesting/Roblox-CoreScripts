local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent

local IXPService = game:GetService("IXPService")
local MessageBusService = game:GetService("MessageBusService")

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local SocialModalsCommon = require(parent.SocialModalsCommon)
local Promise = require(parent.Promise)
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue

local default = PermissionsProtocol.default
local list = { PermissionsProtocol.Permissions.CONTACTS_ACCESS }
local EnumScreens = SocialModalsCommon.EnumScreens
local settingsRoute = require(parent.LinkingProtocol).Enums.SettingsRoute

local SharedFlags = require(parent.SharedFlags)
local FFlagCIDeeplinkEnabledForAll = SharedFlags.FFlagCIDeeplinkEnabledForAll
local FFlagCiDeprecateFindFriendsModal = SharedFlags.FFlagCiDeprecateFindFriendsModal
local FFlagAddFriendsPageFAEUpsell = SharedFlags.FFlagAddFriendsPageFAEUpsell

local autoPromptStatus = require(script.Parent.Parent.Signals.autoPromptStatus)

local messageId = MessageBusService:GetMessageId("Realtime", "appResume")

local function useBeginContactImporter(p)
	local navigation = useNavigation()
	local state, setState = React.useState(false)

	local appPolicy = useAppPolicy(function(p)
		return p.getContactImporterEnabled()
	end)

	local entryPoint = p and p.entryPoint or nil
	local deepValue = getDeepValue(navigation, "state.routeName") or {}
	local isContactImporter = deepValue == EnumScreens.ContactImporter

	local appPolicy2 = useAppPolicy(function(p)
		return p.getContactImporterEncouraged()
	end)

	local userExperiment
	if not FFlagCIDeeplinkEnabledForAll then
		userExperiment = RoactAppExperiment.useUserExperiment(
			{ AppUserLayers.ContactImporterDevicePermissionNeededModalExposure },
			function(dict)
				local v = dict[AppUserLayers.ContactImporterDevicePermissionNeededModalExposure] or {}
				return v.systemSettingsDeeplinkEnabled
			end,
			false
		)
	end

	local flag = not appPolicy2

	local callback = React.useCallback(function(p)
		local flag = p.status == PermissionsProtocol.Status.AUTHORIZED
		setState(flag)

		if flag then
			navigation.navigate(EnumScreens.ContactsList, {
				shouldUpdateUserSettings = true,
				entrypoint = entryPoint,
			})
		end
	end, { navigation, entryPoint })

	local callback2 = React.useCallback(function(p)
		local status = p.status

		if status == PermissionsProtocol.Status.AUTHORIZED then
			setState(true)
			if FFlagAddFriendsPageFAEUpsell then
				autoPromptStatus.setStatus(false)
			end
		elseif status == PermissionsProtocol.Status.DENIED then
			if appPolicy2 then
				if FFlagAddFriendsPageFAEUpsell then
					local startTime = os.clock()

					default:requestPermissions(list)
						:andThen(function(p)
							local status = os.clock() - startTime >= 0.5
								or p.status == PermissionsProtocol.Status.AUTHORIZED
							autoPromptStatus.setStatus(status)
							return p
						end)
						:andThen(callback)
				else
					default:requestPermissions(list):andThen(callback)
				end
			elseif FFlagAddFriendsPageFAEUpsell then
				autoPromptStatus.setStatus(false)
			end
		elseif FFlagAddFriendsPageFAEUpsell then
			autoPromptStatus.setStatus(false)
		end
		return Promise.resolve(p.status)
	end, { callback, appPolicy2 })

	local callback3 = React.useCallback(
		function()
			if FFlagCiDeprecateFindFriendsModal and isContactImporter then
				default:requestPermissions(list):andThen(function(p)
					if p.status == PermissionsProtocol.Status.AUTHORIZED then
						setState(true)
						navigation.replace(EnumScreens.ContactsList, { entrypoint = entryPoint })
					else
						navigation.replace(EnumScreens.SettingsPermissionInteractiveAlert, {
							settingsRoute = settingsRoute.Contacts,
						})
					end
				end)
			elseif appPolicy2 then
				if state then
					navigation.navigate(EnumScreens.ContactsList, { entrypoint = entryPoint })
				else
					if not FFlagCIDeeplinkEnabledForAll then
						IXPService:LogUserLayerExposure(
							AppUserLayers.ContactImporterDevicePermissionNeededModalExposure
						)
					end
					if userExperiment or FFlagCIDeeplinkEnabledForAll then
						navigation.navigate(EnumScreens.SettingsPermissionInteractiveAlert, {
							settingsRoute = settingsRoute.Contacts,
						})
					else
						navigation.navigate(EnumScreens.ContactsRevokedAccessDialog)
					end
				end
			elseif flag then
				default:requestPermissions(list):andThen(function(p)
					if p.status == PermissionsProtocol.Status.AUTHORIZED then
						navigation.navigate(EnumScreens.ContactsList, { entrypoint = entryPoint })
					else
						if not FFlagCIDeeplinkEnabledForAll then
							IXPService:LogUserLayerExposure(
								AppUserLayers.ContactImporterDevicePermissionNeededModalExposure
							)
						end
						if userExperiment or FFlagCIDeeplinkEnabledForAll then
							navigation.navigate(EnumScreens.SettingsPermissionInteractiveAlert, {
								settingsRoute = settingsRoute.Contacts,
							})
						else
							navigation.navigate(EnumScreens.ContactsRevokedAccessDialog)
						end
					end
				end)
			end
		end,
		{
			state,
			appPolicy,
			appPolicy2,
			flag,
			entryPoint,
			userExperiment,
		}
	)

	React.useEffect(function()
		if FFlagAddFriendsPageFAEUpsell then
			autoPromptStatus.setStatus(nil)
		end
		local permissions = default:hasPermissions(list)
		if appPolicy and (appPolicy2 or flag) then
			permissions:andThen(callback2)
		elseif FFlagAddFriendsPageFAEUpsell then
			autoPromptStatus.setStatus(false)
		end

		if FFlagAddFriendsPageFAEUpsell then
			return function()
				autoPromptStatus.setStatus(nil)
			end
		end
		return nil
	end, { appPolicy, appPolicy2, flag })

	React.useEffect(function()
		if userExperiment or FFlagCIDeeplinkEnabledForAll then
			local connection = MessageBusService:Subscribe(
				messageId,
				function()
					default:hasPermissions(list):andThen(function(p)
						local v = p and p.status == PermissionsProtocol.Status.AUTHORIZED
						if v then
							setState(true)
						end
					end)
				end,
				false,
				true
			)
			return function()
				connection:Disconnect()
			end
		end
		return nil
	end, { userExperiment })

	if appPolicy then
		if appPolicy2 or flag then
			return state, callback3
		end
		return nil, nil
	end

	return nil, nil
end

return useBeginContactImporter