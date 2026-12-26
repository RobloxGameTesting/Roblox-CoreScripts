local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local v = { shareCount = 0, hasShared = false }

local function createShareCountsStore()
	local signal, fn = createSignal({})

	local dict = {}

	local function getShareInfo(key: string)
		if dict[key] == nil then
			dict[key] = createComputed(function(p)
				return signal(p)[key] or v
			end)
		end
		return dict[key]
	end

	local function setBatchShareCounts(items)
		fn(function(dict)
			local clone = table.clone(dict)
			for k, item in items do
				local entry = dict[k]
				if entry ~= nil and entry.hasShared and not item.hasShared then
					clone[k] = {
						shareCount = math.max(entry.shareCount, item.shareCount),
						hasShared = true,
					}
				else
					clone[k] = item
				end
			end
			return clone
		end)
	end

	local function setShareCount(key: string, shareCount: number, hasShared: boolean)
		fn(function(p)
			return (Cryo.Dictionary.union(p, {
				[key] = {
					shareCount = shareCount,
					hasShared = hasShared,
				},
			}))
		end)
	end

	local function markShared(key: string)
		local result = signal(false)
		local v2 = result[key] or v
		if v2.hasShared then
			return
		end
		fn((Cryo.Dictionary.union(result, {
			[key] = {
				shareCount = v2.shareCount + 1,
				hasShared = true,
			},
		})))
	end

	local function clear()
		fn({})
		table.clear(dict)
	end

	return {
		getShareInfoByMomentId = signal,
		getShareInfo = getShareInfo,
		setBatchShareCounts = setBatchShareCounts,
		setShareCount = setShareCount,
		markShared = markShared,
		clear = clear,
	}
end

return createShareCountsStore