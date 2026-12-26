local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local Lumberyak = require(parent.Lumberyak)
local SharedFlags = require(parent.SharedFlags)
local FFlagUserProfilePlatformProfile = SharedFlags.FFlagUserProfilePlatformProfile
local PlatformProfileRequest = require(parent.GraphQLServer.PlatformProfileRequest)
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local maxLevel = game:DefineFastString("UserProfileStoreMaxLoggingLevel", Lumberyak.Logger.Levels.Error)
local defineFastInt = game:DefineFastInt("UserProfileStoreHttpTimeout", 1500)
local FIntUserProfileStoreBatchSize = SharedFlags.FIntUserProfileStoreBatchSize
local duration = game:DefineFastInt("UserProfileStoreQueueProcessDelay", 1)
local FFlagEnableVerifiedBadgeStore = SharedFlags.FFlagEnableVerifiedBadgeStore
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local UserProfileModel = require(script.Parent.UserProfileModel)
local FFlagUserProfileStoreSplitPlatformFields = require(UserProfiles.Flags.FFlagUserProfileStoreSplitPlatformFields)
local v = FFlagUserProfilePlatformProfile and FFlagUserProfileStoreSplitPlatformFields

local computed = createComputed(function(_)
	local UrlBuilder = require(parent.UrlBuilder)
	local urlBuilder = UrlBuilder.UrlBuilder
	local urlBase = UrlBuilder.UrlBase

	local logger = Lumberyak.Logger.new(nil, "UserProfileStore")
	logger:setContext({ prefix = "[UserProfileStore] " })
	logger:addSink({
		maxLevel = maxLevel,
		log = function(_, _, _) end,
	})

	local HttpService = game:GetService("HttpService")
	local url = urlBuilder.new({
		base = urlBase.APIS,
		path = "user-profile-api/v1/user/profiles/get-profiles",
	})()
	local timeout = defineFastInt

	local v2 = {
		USERNAME = "names.username",
		DISPLAY_NAME = "names.displayName",
		COMBINED_NAME = "names.combinedName",
		IN_EXPERIENCE_COMBINED_NAME = "names.inExperienceCombinedName",
		PLATFORM_NAME = "names.platformName",
		CONTACT_NAME = "names.contactName",
		ALIAS = "names.alias",
		PLATFORM_PROFILE_ID = "platformProfileId",
		IS_VERIFIED = FFlagEnableVerifiedBadgeStore and "isVerified" or nil,
		HAS_ROBLOX_SUBSCRIPTION = FFlagEnableBlackbirdCheck and "hasRobloxSubscription" or nil,
	}

	local userProfileModels = {}
	local dict = {}
	local valuesByKey = {}
	local flag = false

	local function getOrCreateByUserId(key: string) -- 4 equivalent calls inferred from this helper
		local userProfileModel = userProfileModels[key]
		if userProfileModel ~= nil then
			logger:trace("Found profile: {}", key)
			return userProfileModel
		end

		logger:trace("Creating profile: {}", key)
		local userProfileModel2 = UserProfileModel.create(key)
		userProfileModels[key] = userProfileModel2
		return userProfileModel2
	end

	local list = { v2.PLATFORM_NAME, v2.PLATFORM_PROFILE_ID }
	local clone = table.clone(list)
	table.sort(clone)
	local text = table.concat(clone, ",")

	local function performBatchFetch(userIds, text2: string, list, flag: boolean)
		if #userIds == 0 then
			logger:trace("No more ids to fetch. Setting result.")
			for _, item in ipairs(list) do
				local list2 = {}
				local entry = dict[text2]
				for _, userId in item.userIds do
					local entry2 = entry[userId]
					if entry2 then
						logger:trace("Found cached profile: {}", userId)
						table.insert(list2, entry2)
					else
						logger:debug("Expected cached profile: {}", userId)
					end
				end

				local result = {
					status = flag and "success" or "failed",
					data = list2,
				}
				item.setResult(result)
				local callback = item.callback
				if callback ~= nil then
					callback(result)
				end
			end
			return
		end

		local userIds2 = {}
		local userIds3

		if #userIds > FIntUserProfileStoreBatchSize then
			userIds3 = {}
			for i = 1, FIntUserProfileStoreBatchSize do
				table.insert(userIds3, userIds[i])
			end
			for i = FIntUserProfileStoreBatchSize + 1, #userIds do
				table.insert(userIds2, userIds[i])
			end
		else
			userIds3 = userIds
		end

		local parts = string.split(text2, ",")
		local includePlatformProfile
		if FFlagUserProfilePlatformProfile and PlatformProfileRequest.hasPlatformFields(parts) then
			includePlatformProfile = true
		end
		local body = HttpService:JSONEncode({
			userIds = userIds3,
			fields = parts,
			includePlatformProfile = includePlatformProfile,
		})
		logger:debug("Fetching: {}", body)

		local internal = HttpService:RequestInternal({
			Url = url,
			Method = "POST",
			Body = body,
			Timeout = timeout,
			CachePolicy = Enum.HttpCachePolicy.None,
			Priority = 0,
			Headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
			RequestType = Enum.HttpRequestType.Default,
		})

		internal:Start(function(p, p2)
			if p == true then
				local body2 = p2.Body
				if body2 ~= nil then
					local _, result = pcall(function()
						return HttpService:JSONDecode(body2)
					end)
					if result ~= nil then
						logger:trace("Fetched: {}\nresponse: {}", body, body2)
						local profileDetails = result.profileDetails
						if profileDetails ~= nil then
							if FFlagUserProfilePlatformProfile then
								profileDetails = PlatformProfileRequest.normalizeProfiles(profileDetails, parts)
							end
							local entry = dict[text2]
							for _, profileDetail in ipairs(profileDetails) do
								local userId = tostring(profileDetail.userId)
								local result2 = getOrCreateByUserId(userId) -- inferred equivalent call
								if profileDetail then
									logger:trace("Updating profile: {}", userId)
									UserProfileModel.update(result2, profileDetail)
								end
								entry[userId] = result2
							end

							if v and text2 == text then
								for _, userId in userIds3 do
									if entry[userId] == nil then
										local result2 = getOrCreateByUserId(userId) -- inferred equivalent call
										UserProfileModel.update(
											result2,
											PlatformProfileRequest.normalizeProfiles({ { userId = userId } }, parts)[1]
										)
										entry[userId] = result2
									end
								end
							end
						end
					end
				end
			else
				logger:error("Error fetching")
			end

			performBatchFetch(userIds2, text2, list, p ~= false and flag)
		end)
	end

	local function processQueuedRequests()
		for k, list in pairs(valuesByKey) do
			logger:trace("Processing requests ({}) for fields: {}", #list, k)
			local userIds = {}
			local userIds2 = {}
			local entry = dict[k]
			for _, item in ipairs(list) do
				for _, userId in ipairs(item.userIds) do
					if userIds[userId] == nil then
						userIds[userId] = userId
						if entry[userId] == nil then
							table.insert(userIds2, userId)
						end
					end
				end
			end
			performBatchFetch(userIds2, k, table.clone(list), true)
		end

		valuesByKey = {}
	end

	local function fetchByUserIds(userIds, fields, callback)
		table.sort(fields)
		local text = table.concat(fields, ",")

		local v = dict[text]
		if v == nil then
			v = {}
			dict[text] = v
		end

		local list = {}
		local flag2 = false
		for _, userId in userIds do
			local entry = v[userId]
			if entry == nil and flag2 == false then
				flag2 = true
			end
			table.insert(list, entry or getOrCreateByUserId(userId)) -- inferred equivalent call
		end

		if flag2 == false then
			logger:trace("All requested profiles are cached. Calling back early")

			local v3 = {
				status = "success",
				data = list,
			}
			local signal = createSignal(v3)
			if callback ~= nil then
				callback(v3)
			end
			return signal
		end

		local v3 = {
			status = "fetching",
			data = list,
		}
		local signal, setResult = createSignal(v3)

		local list2 = valuesByKey[text]
		if list2 == nil then
			list2 = {}
			valuesByKey[text] = list2
		end

		table.insert(list2, {
			userIds = userIds,
			getResult = signal,
			setResult = setResult,
			callback = callback,
		})

		if not flag then
			flag = true
			if FFlagEnableBlackbirdCheck then
				task.defer(function()
					processQueuedRequests()
					flag = false
				end)
			else
				task.delay(duration, function()
					processQueuedRequests()
					flag = false
				end)
			end
		end
		if callback ~= nil then
			callback(v3)
		end
		return signal
	end

	local function getNameFields(flag: boolean?)
		local nameFields = {
			v2.COMBINED_NAME,
			v2.DISPLAY_NAME,
			v2.USERNAME,
			v2.IN_EXPERIENCE_COMBINED_NAME,
			v2.CONTACT_NAME,
			v2.ALIAS,
		}

		if not FFlagUserProfilePlatformProfile or flag and not v then
			table.insert(nameFields, v2.PLATFORM_NAME)
			table.insert(nameFields, v2.PLATFORM_PROFILE_ID)
		end

		if FFlagEnableVerifiedBadgeStore then
			table.insert(nameFields, v2.IS_VERIFIED)
		end

		if FFlagEnableBlackbirdCheck then
			table.insert(nameFields, v2.HAS_ROBLOX_SUBSCRIPTION)
		end

		return nameFields
	end

	local function getPlatformFields() -- 2 equivalent calls inferred from this helper
		return table.clone(list)
	end

	local function combineFetchResults(p, p2) -- 2 equivalent calls inferred from this helper
		local status = "success"
		if p.status == "fetching" or p2.status == "fetching" then
			status = "fetching"
		elseif p.status == "failed" or p2.status == "failed" then
			status = "failed"
		end
		return { status = status, data = p.data }
	end

	local function fetchNamesAndPlatformFieldsByUserIds(userIds, callback)
		local v
		local v3
		local status
		local function report() -- 2 equivalent calls inferred from this helper
			if callback == nil or v == nil or v3 == nil then
				return
			end
			local combinedFetchResults = combineFetchResults(v, v3) -- inferred equivalent call
			if combinedFetchResults.status ~= status then
				status = combinedFetchResults.status
				callback(combinedFetchResults)
			end
		end

		local fn = fetchByUserIds(userIds, getNameFields(false), function(p)
			v = p
			report() -- inferred equivalent call
		end)
		local fn2 = fetchByUserIds(userIds, getPlatformFields(), function(p) -- inferred equivalent call
			v3 = p
			report() -- inferred equivalent call
		end)

		return createComputed(function(p)
			return combineFetchResults(fn(p), fn2(p)) -- inferred equivalent call
		end)
	end

	local function fetchNamesByUserIds(userIds, callback, flag: boolean?)
		if v and flag then
			return fetchNamesAndPlatformFieldsByUserIds(userIds, callback)
		end
		return fetchByUserIds(userIds, getNameFields(flag), callback)
	end

	local function updateFromHydration(items)
		for k, item in items do
			local v = if item.userId ~= nil then tostring(item.userId) else k
			local result = getOrCreateByUserId(v) -- inferred equivalent call
			UserProfileModel.update(result, {
				names = {
					username = item.username,
					displayName = item.displayName,
				},
				isVerified = item.isVerified,
			})
		end
	end

	local function invalidateCachedProfiles(list, items)
		table.sort(list)
		local text = table.concat(list, ",")

		local entry = dict[text]
		if entry == nil then
			return
		end

		if items ~= nil then
			for _, item in items do
				entry[item] = nil
			end
		end
	end

	local function invalidateCachedNamesForUserIds(items)
		if v then
			invalidateCachedProfiles(getNameFields(false), items)
			invalidateCachedProfiles(getPlatformFields(), items) -- inferred equivalent call
			return
		end
		if FFlagUserProfilePlatformProfile then
			invalidateCachedProfiles(getNameFields(false), items)
			invalidateCachedProfiles(getNameFields(true), items)
			return
		end
		local list = {
			v2.COMBINED_NAME,
			v2.DISPLAY_NAME,
			v2.USERNAME,
			v2.IN_EXPERIENCE_COMBINED_NAME,
			v2.CONTACT_NAME,
			v2.ALIAS,
			v2.PLATFORM_NAME,
			v2.PLATFORM_PROFILE_ID,
		}
		invalidateCachedProfiles(list, items)
	end

	local function getProfileByUserId(key: string)
		return userProfileModels[key]
	end

	return {
		fetchNamesByUserIds = fetchNamesByUserIds,
		updateFromHydration = updateFromHydration,
		getProfileByUserId = getProfileByUserId,
		invalidateCachedNamesForUserIds = invalidateCachedNamesForUserIds,
	}
end)

return {
	get = function()
		return computed(false)
	end,
}