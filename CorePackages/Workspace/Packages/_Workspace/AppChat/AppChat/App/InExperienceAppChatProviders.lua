local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LocalizationService = game:GetService("LocalizationService")

local inExperienceSquadContract = require(AppChat.Contracts).SquadContract.InExperienceSquadContract

local Contexts = require(AppChat.Contexts)
local UnreadMessagesProvider = Contexts.UnreadMessagesProvider
local ParentContainerProvider = Contexts.ParentContainer.ParentContainerProvider

local ApolloClient = require(parent.ApolloClient)
local ApolloProvider = ApolloClient.ApolloProvider

local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RoactRodux = require(parent.RoactRodux)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local SharedFlags = require(parent.SharedFlags)

local squadExternalContractProvider = SquadExternalContractProvider.SquadExternalContractProvider
local SquadLocationEnum = require(parent.SquadsCore.Enums).SquadLocationEnum
local ProviderContainer = RoactUtils.Components.ProviderContainer
local UniversalAppPolicy = require(parent.UniversalAppPolicy).UniversalAppPolicy
local AppFeaturePolicies = require(parent.UniversalAppPolicy).AppFeaturePolicies
local ChatPolicies = require(parent.SocialPolicies).ChatPolicies

local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled

local function InExperienceAppChatProviders(props)
	local providers = React.useMemo(function()
		local list = {}

		table.insert(list, {
			class = ParentContainerProvider,
			props = props.parentContainerContext,
		})

		table.insert(list, {
			class = UnreadMessagesProvider,
			props = { dispatch = props.updateAppChatUnreadMessagesCount },
		})

		table.insert(list, {
			class = RoactRodux.StoreProvider,
			props = { store = props.store },
		})

		table.insert(list, {
			class = ApolloProvider,
			props = { client = props.apolloClient },
		})
		table.insert(list, {
			class = UniversalAppPolicy.Provider,
			props = {
				policy = { AppFeaturePolicies, ChatPolicies },
			},
		})

		if GetFFlagIsSquadEnabled() then
			table.insert(list, {
				class = squadExternalContractProvider,
				props = {
					contract = inExperienceSquadContract,
					squadLocation = SquadLocationEnum.InExperience,
				},
			})
		end

		table.insert(list, {
			class = LocalizationProvider,
			props = { localization = Localization.new(LocalizationService.RobloxLocaleId) },
		})

		return list
	end, {})

	return React.createElement(ProviderContainer, { providers = providers }, props.children)
end

return InExperienceAppChatProviders