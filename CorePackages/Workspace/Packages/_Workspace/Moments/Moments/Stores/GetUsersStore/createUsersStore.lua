local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createUsersStore()
	local signal, fn = createSignal({})

	local dict = {}
	local v = {}

	local function getUserProfile(key: string)
		if dict[key] == nil then
			dict[key] = createComputed(function(p)
				return signal(p)[key] or v
			end)
		end
		return dict[key]
	end

	local function updateUsername(p: number, username: string)
		local text = tostring(p)
		local result = signal(false)
		local v = result[text] or {}
		fn((Cryo.Dictionary.union(result, {
			[text] = Cryo.Dictionary.union(v, { username = username }),
		})))
	end

	local function updateAvatar(p: number, avatarThumbnailUri: string)
		local text = tostring(p)
		local result = signal(false)
		local v = result[text] or {}
		fn((Cryo.Dictionary.union(result, {
			[text] = Cryo.Dictionary.union(v, { avatarThumbnailUri = avatarThumbnailUri }),
		})))
	end

	local function updateMomentsCount(p: number, momentsCount: number)
		local text = tostring(p)
		local result = signal(false)
		local v = result[text] or {}
		fn((Cryo.Dictionary.union(result, {
			[text] = Cryo.Dictionary.union(v, { momentsCount = momentsCount }),
		})))
	end

	local function invalidateMomentsCount(p: number)
		local text = tostring(p)
		local result = signal(false)
		local entry = result[text]
		if not entry then
			return
		end
		fn((Cryo.Dictionary.union(result, {
			[text] = Cryo.Dictionary.join(entry, { momentsCount = Cryo.None }),
		})))
	end

	local function updateUserInfo(p: number, displayName: string, hasVerifiedBadge: boolean)
		local text = tostring(p)
		local result = signal(false)
		local v = result[text] or {}
		fn((Cryo.Dictionary.union(result, {
			[text] = Cryo.Dictionary.union(v, {
				displayName = displayName,
				hasVerifiedBadge = hasVerifiedBadge,
			}),
		})))
	end

	return {
		getUsersByUserId = signal,
		getUserProfile = getUserProfile,
		updateUsername = updateUsername,
		updateAvatar = updateAvatar,
		updateMomentsCount = updateMomentsCount,
		invalidateMomentsCount = invalidateMomentsCount,
		updateUserInfo = updateUserInfo,
	}
end

return createUsersStore