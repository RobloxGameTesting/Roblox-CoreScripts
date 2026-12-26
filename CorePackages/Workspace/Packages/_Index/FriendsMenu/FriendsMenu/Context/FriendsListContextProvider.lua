local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent
local utils = parent2.utils
local parent3 = parent2.Parent

local FriendsMenuDependencies = require(parent2.FriendsMenuDependencies)
local Constants = require(parent2.Constants)
local friendsMenuModalType = require(parent2.friendsMenuModalType)

local React = require(parent3.React)
local Requests = require(parent3.Http).Requests
local UserLib = require(parent3.UserLib)
local RoactUtils = require(parent3.RoactUtils)
local UserProfiles = require(parent3.UserProfiles)
local SharedFlags = require(parent3.SharedFlags)

local GetFFlagEnableFriendsListSearchNormalizationErrorFix = SharedFlags.GetFFlagEnableFriendsListSearchNormalizationErrorFix

local UserModel = UserLib.Models.UserModel
local constants = UserLib.Utils.Constants
local ApiFetchUsersPresences = UserLib.Thunks.ApiFetchUsersPresences
local UpdateUsers = UserLib.Thunks.UpdateUsers
local ThumbnailRequest = UserLib.Utils.ThumbnailRequest
local PreloadUsersThumbnail = UserLib.Thunks.PreloadUsersThumbnail
local networkImpl = FriendsMenuDependencies.networkImpl
local sortFriendsByCorrectedPresenceAndRank = FriendsMenuDependencies.sortFriendsByCorrectedPresenceAndRank

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local FriendsListContext = require(parent.FriendsListContext)
local generateDummyFriends = require(utils.generateDummyFriends)
local DEPRECATED_UsersGetFriends = Requests.DEPRECATED_UsersGetFriends

local UserSorts = Constants.UserSorts
local v = {}
v.InviteAvatarThumbnailType = constants.RbxAvatarThumbnailTypesFromEnum.HeadShot
v.InviteAvatarThumbnailSize = constants.RbxThumbnailSizes.Size150x150
v.InviteAvatarRbxthumbType = constants.RbxthumbTypes.AvatarHeadShot

v.ThumbnailRequest = {
	InviteToGame = { ThumbnailRequest.fromData(
			v.InviteAvatarThumbnailType,
			v.InviteAvatarThumbnailSize
		) },
}

local function FriendsListContextProvider(props)
	local v2 = if props.networkImplOverride then props.networkImplOverride else networkImpl

	local isFetchingFriends, setIsFetchingFriends = React.useState(false)
	local isFriendsListFetchFailed, setIsFriendsListFetchFailed = React.useState(false)
	local userIds, setUserIds = React.useState({})
	local searchFriendsString, setSearchFriendsString = React.useState("")

	local friends, setFriends = React.useState((generateDummyFriends(7)))
	local dispatch = useDispatch()

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = userIds,
		query = UserProfiles.Queries.userProfilesAllNamesByUserIds,
	})

	local function fn(data)
		if not data or not data.isFriend then
			return false
		end

		if props.excludedFriendsSet and props.excludedFriendsSet[data.id] then
			return false
		end

		if searchFriendsString == nil or searchFriendsString == "" then
			return true
		end
		local displayName = data.displayName or ""
		local v = data.name or ""
		local alias = ""
		local contactName = ""
		local platformName = ""

		if userProfilesFetch and userProfilesFetch.data then
			local userProfile = UserProfiles.Selectors.getUserProfileFromId(userProfilesFetch.data, data.id)
			local names = userProfile.names
			if names then
				alias = names.alias or ""
				displayName = names.displayName or ""
				v = names.username or ""
				contactName = names.contactName or ""
				platformName = names.platformName or ""
			end
		end

		local result = utf8.nfdnormalize(displayName)
		local result2 = utf8.nfdnormalize(alias)
		local result3 = utf8.nfdnormalize(contactName)
		local result4 = utf8.nfdnormalize(platformName)
		local result5
		if GetFFlagEnableFriendsListSearchNormalizationErrorFix() then
			pcall(function()
				result5 = utf8.nfdnormalize(searchFriendsString)
			end)
		else
			result5 = utf8.nfdnormalize(searchFriendsString)
		end

		if GetFFlagEnableFriendsListSearchNormalizationErrorFix() then
			return result5 and (string.find(result2:lower(), result5:lower(), 1, true) ~= nil or string.find(
				result3:lower(),
				result5:lower(),
				1,
				true
			) ~= nil or string.find(result4:lower(), result5:lower(), 1, true) ~= nil or string.find(
				result:lower(),
				result5:lower(),
				1,
				true
			) ~= nil) or string.find(v:lower(), searchFriendsString:lower(), 1, true) ~= nil
		end
		return string.find(result2:lower(), result5:lower(), 1, true) ~= nil
			or string.find(result3:lower(), result5:lower(), 1, true) ~= nil
			or string.find(result4:lower(), result5:lower(), 1, true) ~= nil
			or string.find(result:lower(), result5:lower(), 1, true) ~= nil
			or string.find(v:lower(), searchFriendsString:lower(), 1, true) ~= nil
	end

	local function fn2(data) -- 1 equivalent call inferred from this helper
		local combinedName
		if userProfilesFetch and userProfilesFetch.data then
			combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, data.id)
		end
		if combinedName == nil then
			return data.displayName
		end
		return combinedName
	end

	local function fn3(data) -- 1 equivalent call inferred from this helper
		local username
		if userProfilesFetch and userProfilesFetch.data then
			username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, data.id)
		end
		if username == nil then
			return data.name
		end
		return username
	end

	React.useEffect(function()
		local userId
		if Players and Players.LocalPlayer then
			userId = tostring(Players.LocalPlayer.UserId)
		end

		if not isFetchingFriends and userId then
			setIsFetchingFriends(true)
			setIsFriendsListFetchFailed(false)
			DEPRECATED_UsersGetFriends(v2, userId, UserSorts.StatusFrequents)
				:andThen(function(p)
					local responseBody = p.responseBody
					local result = {}
					local userModelsById = {}
					for friendRank, v in pairs(responseBody.data) do
						local id = tostring(v.id)
						v.isFriend = true
						v.friendRank = friendRank
						v.name = ""
						v.displayName = ""

						local userModel = UserModel.fromDataTable(v)

						table.insert(result, id)
						userModelsById[userModel.id] = userModel
					end
					dispatch(UpdateUsers(userModelsById))
					setUserIds(result)
					return result
				end, function(_)
					setIsFetchingFriends(false)
					setIsFriendsListFetchFailed(true)

					return {}
				end)
				:andThen(function(p)
					dispatch(PreloadUsersThumbnail(p, v.ThumbnailRequest.InviteToGame, nil))
					return dispatch(ApiFetchUsersPresences(v2, p))
				end)
				:andThen(function(_)
					setIsFetchingFriends(false)
				end, function(_)
					setIsFetchingFriends(false)
					setIsFriendsListFetchFailed(true)
				end)
		end
	end, {})

	local result = useSelector(function(p)
		return p.Users
	end)

	React.useEffect(function()
		if isFetchingFriends then
			setFriends(generateDummyFriends(7))
		else
			local list = {}
			for _, data in pairs(result) do
				if fn(data) then
					list[#list + 1] = data
					data.displayName = fn2(data) -- inferred equivalent call
					data.name = fn3(data) -- inferred equivalent call
				end
			end
			table.sort(list, sortFriendsByCorrectedPresenceAndRank)
			setFriends(list)
		end
	end, {
		result,
		searchFriendsString,
		tostring(isFetchingFriends),
		tostring(userProfilesFetch and userProfilesFetch.loading),
	})

	return React.createElement(FriendsListContext.Provider, {
		value = {
			friends = friends,
			hasFriends = #userIds > 0,
			isFetchingFriends = isFetchingFriends or props.isLoadingCustomParams,
			isFriendsListFetchFailed = isFriendsListFetchFailed,
			friendsNames = {
				loading = userProfilesFetch and userProfilesFetch.loading,
			},
			searchFriends = setSearchFriendsString,
			searchFriendsString = searchFriendsString,
		},
	}, props.children)
end

return FriendsListContextProvider