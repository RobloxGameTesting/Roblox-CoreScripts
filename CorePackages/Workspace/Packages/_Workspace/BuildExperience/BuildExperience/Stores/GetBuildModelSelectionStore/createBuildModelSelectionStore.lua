local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local function createBuildModelSelectionStore(p: number?)
	local function createAccount()
		return {
			userId = if p ~= nil then tostring(p) else LocalUserIdStore.getCurrentUserId(false),
			entries = {},
		}
	end
	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(createAccount)

	local count = 0

	local function isAuthenticated(p): boolean -- 2 equivalent calls inferred from this helper
		return (tonumber(p.userId) or 0) > 0
	end

	local function createEntry(p, identity: string)
		local signal, fn = Signals.createSignal({ intendedTier = "default" })
		local computed = Signals.createComputed(function(p)
			local result = signal(p)
			return table.freeze({
				intendedTier = result.intendedTier,
				isBusy = result.lock ~= nil,
			})
		end, function(a, b)
			return a.intendedTier == b.intendedTier and a.isBusy == b.isBusy
		end)

		local done = false
		local signal2, fn2 = Signals.createSignal(true)

		local function isCurrent(p2) -- 5 equivalent calls inferred from this helper
			return sessionScopedSignal(p2) == p and signal2(p2)
		end

		local function selectTier(intendedTier: string): boolean
			if
				not isCurrent(nil) -- inferred equivalent call
				or signal(false).lock ~= nil
				or intendedTier ~= "default" and intendedTier ~= "advanced"
			then
				return false
			end
			fn({ intendedTier = intendedTier })
			done = true
			return true
		end

		local function restoreTier(intendedTier: string): boolean
			if not isCurrent(nil) or done or intendedTier ~= "default" and intendedTier ~= "advanced" then -- inferred equivalent call
				return false
			end

			done = true
			local clone = table.clone(signal(false))
			clone.intendedTier = intendedTier
			fn(clone)
			return true
		end

		local function acquireLock()
			if not isCurrent(nil) or signal(false).lock ~= nil then -- inferred equivalent call
				return nil
			end
			local lock = table.freeze({})
			local clone = table.clone(signal(false))
			clone.lock = lock
			fn(clone)
			return lock
		end

		local function releaseLock(lock): boolean
			if not isCurrent(nil) or signal(false).lock == nil or signal(false).lock ~= lock then -- inferred equivalent call
				return false
			end
			local clone = table.clone(signal(false))
			clone.lock = nil
			fn(clone)
			return true
		end

		return {
			identity = identity,
			retainers = 0,
			discardRequested = false,
			invalidate = function()
				fn2(false)
			end,
			entry = {
				getSelection = function(p)
					if isCurrent(p) then -- inferred equivalent call
						return (computed(p))
					end
					return nil
				end,
				selectTier = selectTier,
				restoreTier = restoreTier,
				acquireLock = acquireLock,
				releaseLock = releaseLock,
			},
		}
	end

	local function getUniverse(p: number, p2)
		local result = sessionScopedSignal(p2)
		if not isAuthenticated(result) or p <= 0 then -- inferred equivalent call
			return nil
		end
		local text = `universe:{p}`
		if result.entries[text] == nil then
			result.entries[text] = createEntry(result, text)
		end
		return result.entries[text].entry
	end

	local function getDraft(key: string, p)
		local entry = sessionScopedSignal(p).entries[key]
		return if entry ~= nil then entry.entry else nil
	end

	local function createDraft(): string?
		local result = sessionScopedSignal(false)
		if not isAuthenticated(result) then -- inferred equivalent call
			return nil
		end
		count += 1
		local text = `draft:{count}`
		result.entries[text] = createEntry(result, text)
		return text
	end

	local function promoteDraft(identity: string, createdUniverseId: number): boolean -- 1 equivalent call inferred from this helper
		local result = sessionScopedSignal(false)
		local entry = result.entries[identity]
		if entry == nil or createdUniverseId <= 0 then
			return false
		end
		local identity2 = `universe:{createdUniverseId}`
		if entry.identity ~= identity then
			return entry.identity == identity2
		end

		if result.entries[identity2] ~= nil then
			return false
		end
		entry.identity = identity2
		result.entries[identity2] = entry
		return true
	end

	local function discardDraft(identity: string): boolean
		local result = sessionScopedSignal(false)
		local entry = result.entries[identity]
		if entry == nil then
			return false
		end
		if entry.retainers > 0 then
			entry.discardRequested = true
			return true
		end
		if entry.identity == identity and entry.createdUniverseId ~= nil then
			promoteDraft(identity, entry.createdUniverseId) -- inferred equivalent call
		end
		result.entries[identity] = nil
		if entry.identity == identity then
			entry.invalidate()
		end
		return true
	end

	local function retainDraftForCreation(identity: string)
		local result = sessionScopedSignal(false)
		local entry = result.entries[identity]
		if entry == nil then
			return nil
		end
		entry.retainers += 1
		local done = false
		return function(createdUniverseId: number?)
			if done then
				return
			end
			done = true
			entry.retainers -= 1
			if sessionScopedSignal(false) == result then
				if createdUniverseId ~= nil then
					entry.createdUniverseId = createdUniverseId
				end
				if entry.retainers == 0 and entry.discardRequested then
					discardDraft(identity)
				end
			end
		end
	end

	return {
		getUniverse = getUniverse,
		getDraft = getDraft,
		createDraft = createDraft,
		retainDraftForCreation = retainDraftForCreation,
		promoteDraft = promoteDraft,
		discardDraft = discardDraft,
		reset = function()
			fn(createAccount())
		end,
	}
end

return createBuildModelSelectionStore