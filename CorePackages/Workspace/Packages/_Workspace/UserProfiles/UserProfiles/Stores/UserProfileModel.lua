local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableVerifiedBadgeStore = SharedFlags.FFlagEnableVerifiedBadgeStore
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

local function update(data, data2)
	if not data2 or type(data2) ~= "table" then
		return
	end

	local names = data2.names
	if names and type(names) == "table" then
		local username = names.username
		if username and type(username) == "string" then
			data.names.setUsername(username)
		end
		local displayName = names.displayName
		if displayName and type(displayName) == "string" then
			data.names.setDisplayName(displayName)
		end
		local combinedName = names.combinedName
		if combinedName and type(combinedName) == "string" then
			data.names.setCombinedName(combinedName)
		end
		local inExperienceCombinedName = names.inExperienceCombinedName
		if inExperienceCombinedName and type(inExperienceCombinedName) == "string" then
			data.names.setInExperienceCombinedName(inExperienceCombinedName)
		end
		local platformName = names.platformName
		if platformName and type(platformName) == "string" then
			data.names.setPlatformName(platformName)
		end
		local contactName = names.contactName
		if contactName and type(contactName) == "string" then
			data.names.setContactName(contactName)
		end
		local alias = names.alias
		if alias and type(alias) == "string" then
			data.names.setAlias(alias)
		end
	end

	local platformProfileId = data2.platformProfileId
	if platformProfileId and type(platformProfileId) == "string" then
		data.setPlatformProfileId(platformProfileId)
	end

	local isVerified = if FFlagEnableVerifiedBadgeStore then data2.isVerified else nil
	if isVerified ~= nil and type(isVerified) == "boolean" then
		data.setIsVerified(isVerified)
	end

	local hasRobloxSubscription = if FFlagEnableBlackbirdCheck then data2.hasRobloxSubscription else nil
	if hasRobloxSubscription ~= nil and type(hasRobloxSubscription) == "boolean" then
		data.setHasRobloxSubscription(hasRobloxSubscription)
	end
end

local function create(userId: string)
	local signal, setUsername = createSignal("")
	local signal2, setDisplayName = createSignal("")
	local signal3, setCombinedName = createSignal("")
	local signal4, setInExperienceCombinedName = createSignal("")
	local signal5, setPlatformName = createSignal("")
	local signal6, setContactName = createSignal("")
	local signal7, setAlias = createSignal("")
	local signal8, setPlatformProfileId = createSignal("")
	local signal9, v
	if FFlagEnableVerifiedBadgeStore then
		signal9, v = createSignal(false)
	end

	local signal10, v2
	if FFlagEnableBlackbirdCheck then
		signal10, v2 = createSignal(false)
	end

	return {
		userId = userId,
		names = {
			getUsername = signal,
			setUsername = setUsername,
			getDisplayName = signal2,
			setDisplayName = setDisplayName,
			getCombinedName = signal3,
			setCombinedName = setCombinedName,
			getInExperienceCombinedName = signal4,
			setInExperienceCombinedName = setInExperienceCombinedName,
			getPlatformName = signal5,
			setPlatformName = setPlatformName,
			getContactName = signal6,
			setContactName = setContactName,
			getAlias = signal7,
			setAlias = setAlias,
		},
		getPlatformProfileId = signal8,
		setPlatformProfileId = setPlatformProfileId,
		getIsVerified = if FFlagEnableVerifiedBadgeStore then signal9 else nil,
		setIsVerified = if FFlagEnableVerifiedBadgeStore then v else nil,
		getHasRobloxSubscription = if FFlagEnableBlackbirdCheck then signal10 else nil,
		setHasRobloxSubscription = if FFlagEnableBlackbirdCheck then v2 else nil,
	}
end

return {
	update = update,
	create = create,
}