local snapshot

local function setSnapshot(snapshot2)
	snapshot = snapshot2
end

local function getSnapshot()
	return snapshot
end

local function clearSnapshot()
	snapshot = nil
end

return {
	setSnapshot = setSnapshot,
	getSnapshot = getSnapshot,
	clearSnapshot = clearSnapshot,
}