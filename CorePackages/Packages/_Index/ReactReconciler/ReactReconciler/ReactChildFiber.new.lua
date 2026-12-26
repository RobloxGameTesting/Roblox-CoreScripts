-- 29 of 30 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error

local console = require(Package.Shared).console
local describeError = require(Package.Shared).describeError

local __DEV__ = ReactGlobals.__DEV__

local Shared = require(Package.Shared)

local React = require(Package.React)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local getComponentName = require(Package.Shared).getComponentName
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local Placement = ReactFiberFlags.Placement
local Deletion = ReactFiberFlags.Deletion
local ReactSymbols = require(Package.Shared).ReactSymbols
local getIteratorFn = ReactSymbols.getIteratorFn
local REACT_ELEMENT_TYPE = ReactSymbols.REACT_ELEMENT_TYPE
local REACT_FRAGMENT_TYPE = ReactSymbols.REACT_FRAGMENT_TYPE
local REACT_PORTAL_TYPE = ReactSymbols.REACT_PORTAL_TYPE
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE
local REACT_BLOCK_TYPE = ReactSymbols.REACT_BLOCK_TYPE
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local FunctionComponent = ReactWorkTags.FunctionComponent
local ClassComponent = ReactWorkTags.ClassComponent
local HostText = ReactWorkTags.HostText
local HostPortal = ReactWorkTags.HostPortal
local ForwardRef = ReactWorkTags.ForwardRef
local Fragment = ReactWorkTags.Fragment
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local Block = ReactWorkTags.Block
local invariant = require(Package.Shared).invariant
local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local enableLazyElements = ReactFeatureFlags.enableLazyElements
local enableBlocksAPI = ReactFeatureFlags.enableBlocksAPI

local ReactFibernew = require(script.Parent["ReactFiber.new"])
local createWorkInProgress = ReactFibernew.createWorkInProgress
local resetWorkInProgress = ReactFibernew.resetWorkInProgress
local createFiberFromElement = ReactFibernew.createFiberFromElement
local createFiberFromFragment = ReactFibernew.createFiberFromFragment
local createFiberFromText = ReactFibernew.createFiberFromText
local createFiberFromPortal = ReactFibernew.createFiberFromPortal

local ReactFiberHotReloadingnew = require(script.Parent["ReactFiberHotReloading.new"])

local isCompatibleFamilyForHotReloading = ReactFiberHotReloadingnew.isCompatibleFamilyForHotReloading

local New = {}

local didWarnAboutMaps

local ownerHasFunctionTypeWarning
local function warnForMissingKey(_, _) end

if __DEV__ then
	didWarnAboutMaps = false

	local ownerHasKeyUseWarning = {}
	ownerHasFunctionTypeWarning = {}

	warnForMissingKey = function(child, returnFiber)
		if child == nil or type(child) ~= "table" then
			return
		end
		if not child._store or child._store.validated or child.key ~= nil then
			return
		end
		invariant(
			child._store ~= nil and type(child._store) == "table",
			"React Component in warnForMissingKey should have a _store. This error is likely caused by a bug in React. Please file an issue."
		)

		child._store.validated = true

		local componentName = getComponentName(returnFiber.type) or "Component"

		if ownerHasKeyUseWarning[componentName] then
			return
		end
		ownerHasKeyUseWarning[componentName] = true

		console.error(
			'Each child in a list should have a unique "key" prop. See https://reactjs.org/link/warning-keys for more information.'
		)
	end
end

local isArray = Array.isArray

function coerceRef(returnFiber, current, element)
	local mixedRef = element.ref
	if mixedRef ~= nil and type(mixedRef) == "string" then
		if not element._owner or not element._self or element._owner.stateNode == element._self then
			local componentName
			if __DEV__ then
				componentName = getComponentName(returnFiber.type) or "Component"
			else
				componentName = "<enable __DEV__ mode for component names>"
			end

			error(
				Error.new(
					string.format(
						'Component "%s" contains the string ref "%s". Support for string refs has been removed. We recommend using useRef() or createRef() instead. Learn more about using refs safely here: https://reactjs.org/link/strict-mode-string-ref',
						componentName,
						tostring(mixedRef)
					)
				)
			)
		end

		if not element._owner then
			error(
				"Expected ref to be a function or an object returned by React.createRef(), or nil."
			)
		end
	end

	return mixedRef
end

local function warnOnFunctionType(returnFiber) -- 4 equivalent calls inferred from this helper
	if __DEV__ then
		local componentName = getComponentName(returnFiber.type) or "Component"

		if ownerHasFunctionTypeWarning[componentName] then
			return
		end
		ownerHasFunctionTypeWarning[componentName] = true

		console.error(
			"Functions are not valid as a React child. This may happen if you return a Component instead of <Component /> from render. Or maybe you meant to call this function rather than return it."
		)
	end
end

function resolveLazyType(lazyComponent)
	local payload = lazyComponent._payload
	local init = lazyComponent._init
	local ok, result = xpcall(init, describeError, payload)
	if not ok then
		return lazyComponent
	end

	return result
end

local function ChildReconciler(shouldTrackSideEffects)
	local function deleteChild(returnFiber, childToDelete) -- 7 equivalent calls inferred from this helper
		if not shouldTrackSideEffects then
			return
		end
		local deletions = returnFiber.deletions
		if deletions == nil then
			returnFiber.deletions = { childToDelete }
			returnFiber.flags = bit32.bor(returnFiber.flags, Deletion)
		else
			table.insert(deletions, childToDelete)
		end
	end

	local function deleteRemainingChildren(returnFiber, currentFirstChild) -- 10 equivalent calls inferred from this helper
		if not shouldTrackSideEffects then
			return nil
		end

		local childToDelete = currentFirstChild
		while childToDelete ~= nil do
			deleteChild(returnFiber, childToDelete) -- inferred equivalent call
			childToDelete = childToDelete.sibling
		end
		return nil
	end

	local function mapRemainingChildren(returnFiber, currentFirstChild)
		local existingChildren = {}

		local existingChild = currentFirstChild
		while existingChild ~= nil do
			if existingChild.key ~= nil then
				existingChildren[existingChild.key] = existingChild
			else
				existingChildren[existingChild.index] = existingChild
			end
			existingChild = existingChild.sibling
		end
		return existingChildren
	end

	local function useFiber(fiber, pendingProps) -- 9 equivalent calls inferred from this helper
		local clone = createWorkInProgress(fiber, pendingProps)

		clone.index = 1
		if ReactFeatureFlags.enableWorkLoopTrims then
			if clone.sibling ~= nil then
				clone.sibling = nil
			end
		else
			clone.sibling = nil
		end
		return clone
	end

	local function placeChild(newFiber, lastPlacedIndex: number, newIndex: number) -- 6 equivalent calls inferred from this helper
		newFiber.index = newIndex
		if not shouldTrackSideEffects then
			return lastPlacedIndex
		end
		local current = newFiber.alternate
		if current ~= nil then
			local oldIndex = current.index
			if oldIndex < lastPlacedIndex then
				newFiber.flags = bit32.bor(newFiber.flags, Placement)
				return lastPlacedIndex
			end

			return oldIndex
		end

		newFiber.flags = bit32.bor(newFiber.flags, Placement)
		return lastPlacedIndex
	end

	local function placeSingleChild(newFiber) -- 3 equivalent calls inferred from this helper
		if shouldTrackSideEffects and newFiber.alternate == nil then
			newFiber.flags = bit32.bor(newFiber.flags, Placement)
		end
		return newFiber
	end

	local function updateTextNode(returnFiber, current, textContent: string, lanes) -- 2 equivalent calls inferred from this helper
		if current == nil or current.tag ~= HostText then
			local created = createFiberFromText(textContent, returnFiber.mode, lanes)
			created.return_ = returnFiber
			return created
		end
		local existing = useFiber(current, textContent) -- inferred equivalent call
		existing.return_ = returnFiber
		return existing
	end

	local function updateElement(returnFiber, current, element, lanes, keyOverride)
		if current ~= nil then
			if
				current.elementType == element.type
				or __DEV__ and isCompatibleFamilyForHotReloading(current, element)
			then
				local existing = useFiber(current, element.props) -- inferred equivalent call
				if ReactFeatureFlags.enableWorkLoopTrims then
					local ref = coerceRef(returnFiber, current, element)
					if ref ~= nil or existing.ref ~= nil then
						existing.ref = ref
					end
				else
					existing.ref = coerceRef(returnFiber, current, element)
				end
				existing.return_ = returnFiber
				if __DEV__ then
					existing._debugSource = element._source
					existing._debugOwner = element._owner
				end
				return existing
			elseif enableBlocksAPI and current.tag == Block then
				local type_ = element.type
				if type(type_) == "table" and type_["$$typeof"] == REACT_LAZY_TYPE then
					type_ = resolveLazyType(type_)
				end

				if type_["$$typeof"] == REACT_BLOCK_TYPE and type_._render == current.type._render then
					local existing = useFiber(current, element.props) -- inferred equivalent call
					existing.return_ = returnFiber
					existing.type = type_
					if __DEV__ then
						existing._debugSource = element._source
						existing._debugOwner = element._owner
					end
					return existing
				end
			end
		end

		local created = createFiberFromElement(element, returnFiber.mode, lanes, keyOverride)
		created.ref = coerceRef(returnFiber, current, element)
		created.return_ = returnFiber
		return created
	end

	local function updatePortal(returnFiber, current, portal, lanes, keyOverride)
		if
			current == nil
			or current.tag ~= HostPortal
			or current.stateNode.containerInfo ~= portal.containerInfo
			or current.stateNode.implementation ~= portal.implementation
		then
			local created = createFiberFromPortal(portal, returnFiber.mode, lanes, keyOverride)
			created.return_ = returnFiber
			return created
		end

		local existing = useFiber(current, portal.children or {}) -- inferred equivalent call
		existing.return_ = returnFiber
		return existing
	end

	local function updateFragment(returnFiber, current, fragment, lanes, key: string?) -- 6 equivalent calls inferred from this helper
		if current == nil or current.tag ~= Fragment then
			local created = createFiberFromFragment(fragment, returnFiber.mode, lanes, key)
			created.return_ = returnFiber
			return created
		end
		local existing = useFiber(current, fragment) -- inferred equivalent call
		existing.return_ = returnFiber
		return existing
	end

	local function assignStableKey(tableKey, newChild) -- 3 equivalent calls inferred from this helper
		if newChild.key == nil then
			local typeOfTableKey = type(tableKey)
			if typeOfTableKey == "string" or typeOfTableKey == "number" then
				newChild.key = tableKey
			elseif typeOfTableKey == "table" then
				newChild.key = tostring(tableKey)
			end
		end
	end

	local function resolveStableKey(tableKey, newChild) -- 9 equivalent calls inferred from this helper
		local existingKey = newChild.key
		if existingKey ~= nil then
			return existingKey
		end
		local typeOfTableKey = type(tableKey)
		if typeOfTableKey == "string" or typeOfTableKey == "number" then
			return tableKey
		elseif typeOfTableKey == "table" then
			return tostring(tableKey)
		end
		return nil
	end

	local function createChild(returnFiber, newChild, lanes, tableKey)
		if newChild == nil then
			return nil
		end

		local typeOfNewChild = type(newChild)

		if typeOfNewChild == "table" then
			local newChildTypeof = newChild["$$typeof"]
			if ReactFeatureFlags.fixStableKeyMutation then
				if newChildTypeof == REACT_ELEMENT_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					local created = createFiberFromElement(
						newChild,
						returnFiber.mode,
						lanes,
						resolvedKey
					)
					created.ref = coerceRef(returnFiber, nil, newChild)
					created.return_ = returnFiber
					return created
				elseif newChildTypeof == REACT_PORTAL_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					local created = createFiberFromPortal(
						newChild,
						returnFiber.mode,
						lanes,
						resolvedKey
					)
					created.return_ = returnFiber
					return created
				elseif newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call

					return createChild(returnFiber, init(payload), lanes, resolvedKey)
				end
			else
				assignStableKey(tableKey, newChild) -- inferred equivalent call

				if newChildTypeof == REACT_ELEMENT_TYPE then
					local created = createFiberFromElement(newChild, returnFiber.mode, lanes)
					created.ref = coerceRef(returnFiber, nil, newChild)
					created.return_ = returnFiber
					return created
				elseif newChildTypeof == REACT_PORTAL_TYPE then
					local created = createFiberFromPortal(newChild, returnFiber.mode, lanes)
					created.return_ = returnFiber
					return created
				elseif newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init

					return createChild(returnFiber, init(payload), lanes)
				end
			end

			local created = createFiberFromFragment(newChild, returnFiber.mode, lanes, nil)
			created.return_ = returnFiber
			return created
		end

		if typeOfNewChild == "string" or typeOfNewChild == "number" then
			local created = createFiberFromText(tostring(newChild), returnFiber.mode, lanes)
			created.return_ = returnFiber
			return created
		end

		if __DEV__ and typeOfNewChild == "function" then
			warnOnFunctionType(returnFiber) -- inferred equivalent call
		end

		return nil
	end

	local function updateSlot(returnFiber, oldFiber, newChild, lanes, tableKey)
		if newChild == nil then
			return nil
		end

		local key = if oldFiber ~= nil then oldFiber.key else nil

		local typeOfNewChild = type(newChild)

		if typeOfNewChild == "table" then
			local newChildTypeof = newChild["$$typeof"]
			if ReactFeatureFlags.fixStableKeyMutation then
				if newChildTypeof == REACT_ELEMENT_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					if resolvedKey == key then
						if newChild.type == REACT_FRAGMENT_TYPE then
							return updateFragment(returnFiber, oldFiber, newChild.props.children, lanes, key) -- inferred equivalent call
						end

						return updateElement(
							returnFiber,
							oldFiber,
							newChild,
							lanes,
							resolvedKey
						)
					end
					return nil
				end
				if newChildTypeof == REACT_PORTAL_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					if resolvedKey == key then
						return updatePortal(
							returnFiber,
							oldFiber,
							newChild,
							lanes,
							resolvedKey
						)
					end
					return nil
				end
				if newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call

					return updateSlot(
						returnFiber,
						oldFiber,
						init(payload),
						lanes,
						resolvedKey
					)
				end
			else
				assignStableKey(tableKey, newChild) -- inferred equivalent call

				if newChildTypeof == REACT_ELEMENT_TYPE then
					if newChild.key == key then
						if newChild.type == REACT_FRAGMENT_TYPE then
							return updateFragment(returnFiber, oldFiber, newChild.props.children, lanes, key) -- inferred equivalent call
						end

						return updateElement(returnFiber, oldFiber, newChild, lanes)
					end
					return nil
				end
				if newChildTypeof == REACT_PORTAL_TYPE then
					if newChild.key == key then
						return updatePortal(returnFiber, oldFiber, newChild, lanes)
					end
					return nil
				end
				if newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init

					return updateSlot(returnFiber, oldFiber, init(payload), lanes)
				end
			end

			if key ~= nil then
				return nil
			end
			return updateFragment(returnFiber, oldFiber, newChild, lanes) -- inferred equivalent call
		elseif typeOfNewChild == "string" or typeOfNewChild == "number" then
			if key ~= nil then
				return nil
			end
			return updateTextNode(returnFiber, oldFiber, tostring(newChild), lanes) -- inferred equivalent call
		end

		if __DEV__ and typeOfNewChild == "function" then
			warnOnFunctionType(returnFiber) -- inferred equivalent call
		end

		return nil
	end

	local function updateFromMap(existingChildren, returnFiber, newIdx: number, newChild, lanes, tableKey)
		if newChild == nil then
			return nil
		end

		local typeOfNewChild = type(newChild)

		if typeOfNewChild == "table" then
			local newChildTypeof = newChild["$$typeof"]
			if ReactFeatureFlags.fixStableKeyMutation then
				if newChildTypeof == REACT_ELEMENT_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					local existingChildrenKey = if resolvedKey == nil then newIdx else resolvedKey

					local matchedFiber = existingChildren[existingChildrenKey]
					if newChild.type == REACT_FRAGMENT_TYPE then
						return updateFragment(returnFiber, matchedFiber, newChild.props.children, lanes, resolvedKey) -- inferred equivalent call
					end

					return updateElement(
						returnFiber,
						matchedFiber,
						newChild,
						lanes,
						resolvedKey
					)
				elseif newChildTypeof == REACT_PORTAL_TYPE then
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call
					local existingChildrenKey = if resolvedKey == nil then newIdx else resolvedKey

					local matchedFiber = existingChildren[existingChildrenKey]
					return updatePortal(
						returnFiber,
						matchedFiber,
						newChild,
						lanes,
						resolvedKey
					)
				end
				if newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init
					local resolvedKey = resolveStableKey(tableKey, newChild) -- inferred equivalent call

					return updateFromMap(
						existingChildren,
						returnFiber,
						newIdx,
						init(payload),
						lanes,
						resolvedKey
					)
				end
			else
				assignStableKey(tableKey, newChild) -- inferred equivalent call

				if newChildTypeof == REACT_ELEMENT_TYPE then
					local existingChildrenKey = if newChild.key == nil then newIdx else newChild.key

					local matchedFiber = existingChildren[existingChildrenKey]
					if newChild.type == REACT_FRAGMENT_TYPE then
						return updateFragment(returnFiber, matchedFiber, newChild.props.children, lanes, newChild.key) -- inferred equivalent call
					end

					return updateElement(returnFiber, matchedFiber, newChild, lanes)
				elseif newChildTypeof == REACT_PORTAL_TYPE then
					local existingChildrenKey = if newChild.key == nil then newIdx else newChild.key

					local matchedFiber = existingChildren[existingChildrenKey]
					return updatePortal(returnFiber, matchedFiber, newChild, lanes)
				elseif newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
					local payload = newChild._payload
					local init = newChild._init

					return updateFromMap(
						existingChildren,
						returnFiber,
						newIdx,
						init(payload),
						lanes
					)
				end
			end

			return updateFragment(returnFiber, existingChildren[newIdx], newChild, lanes) -- inferred equivalent call
		end

		if typeOfNewChild == "string" or typeOfNewChild == "number" then
			return updateTextNode(returnFiber, existingChildren[newIdx] or nil, tostring(newChild), lanes) -- inferred equivalent call
		end

		if __DEV__ and typeOfNewChild == "function" then
			warnOnFunctionType(returnFiber) -- inferred equivalent call
		end

		return nil
	end

	local function warnOnInvalidKey(child, knownKeys, returnFiber)
		if __DEV__ then
			if child == nil or type(child) ~= "table" then
				return knownKeys
			end

			local childTypeof = child["$$typeof"]
			if childTypeof == REACT_ELEMENT_TYPE or childTypeof == REACT_PORTAL_TYPE then
				warnForMissingKey(child, returnFiber)
				local key = child.key
				if type(key) ~= "string" then return knownKeys end

				if knownKeys == nil then
					knownKeys = {}
					knownKeys[key] = true
				elseif knownKeys[key] then
					console.error(
						"Encountered two children with the same key, `%s`. Keys should be unique so that components maintain their identity across updates. Non-unique keys may cause children to be duplicated and/or omitted — the behavior is unsupported and could change in a future version.",
						key
					)
				else
					knownKeys[key] = true
				end
			elseif childTypeof == REACT_LAZY_TYPE and enableLazyElements then
				local payload = child._payload
				local init = child._init
				warnOnInvalidKey(init(payload), knownKeys, returnFiber)
			end
		end

		return knownKeys
	end

	local function reconcileChildrenArray(returnFiber, currentFirstChild, newChildren, lanes)
		if __DEV__ then
			local knownKeys
			for _, child in newChildren do
				knownKeys = warnOnInvalidKey(child, knownKeys, returnFiber)
			end
		end

		local resultingFirstChild
		local previousNewFiber

		local oldFiber = currentFirstChild
		local lastPlacedIndex = 1
		local newIdx = 1

		local newChildrenCount = #newChildren

		while oldFiber ~= nil and newIdx <= newChildrenCount do
			local nextOldFiber

			if newIdx < oldFiber.index then
				nextOldFiber = oldFiber
				oldFiber = nil
			else
				nextOldFiber = oldFiber.sibling
			end

			local newChildNewIdx = newChildren[newIdx]
			local newFiber
			if newChildNewIdx ~= nil and type(newChildNewIdx) == "table" and newChildNewIdx["$$typeof"] ~= nil then
				newFiber = updateSlot(returnFiber, oldFiber, newChildNewIdx, lanes, newIdx)
			else
				newFiber = updateSlot(returnFiber, oldFiber, newChildNewIdx, lanes)
			end

			if newFiber == nil then
				if oldFiber ~= nil then
					break
				end
				oldFiber = nextOldFiber
				break
			elseif shouldTrackSideEffects and oldFiber and newFiber.alternate == nil then
				deleteChild(returnFiber, oldFiber) -- inferred equivalent call
			end

			lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
			if previousNewFiber == nil then
				resultingFirstChild = newFiber
			else
				previousNewFiber.sibling = newFiber
			end
			previousNewFiber = newFiber
			oldFiber = nextOldFiber

			newIdx += 1
		end

		if newIdx > newChildrenCount then
			deleteRemainingChildren(returnFiber, oldFiber) -- inferred equivalent call

			return resultingFirstChild
		end

		if oldFiber == nil then
			while newIdx <= newChildrenCount do
				local newChildNewIdx = newChildren[newIdx]
				local newFiber
				if newChildNewIdx ~= nil and type(newChildNewIdx) == "table" and newChildNewIdx["$$typeof"] ~= nil then
					newFiber = createChild(returnFiber, newChildNewIdx, lanes, newIdx)
				else
					newFiber = createChild(returnFiber, newChildNewIdx, lanes)
				end

				if newFiber ~= nil then
					lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
					if previousNewFiber == nil then
						resultingFirstChild = newFiber
					else
						previousNewFiber.sibling = newFiber
					end
					previousNewFiber = newFiber
				end
				newIdx += 1
			end
			return resultingFirstChild
		end

		local existingChildren = mapRemainingChildren(returnFiber, oldFiber)

		while newIdx <= newChildrenCount do
			local newChildNewIdx = newChildren[newIdx]
			local newFiber
			if newChildNewIdx ~= nil and type(newChildNewIdx) == "table" and newChildNewIdx["$$typeof"] ~= nil then
				newFiber = updateFromMap(
					existingChildren,
					returnFiber,
					newIdx,
					newChildNewIdx,
					lanes,
					newIdx
				)
			else
				newFiber = updateFromMap(
					existingChildren,
					returnFiber,
					newIdx,
					newChildNewIdx,
					lanes
				)
			end

			if newFiber ~= nil then
				if shouldTrackSideEffects and newFiber.alternate ~= nil then
					existingChildren[if newFiber.key == nil then newIdx else newFiber.key] = nil
				end

				lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
				if previousNewFiber == nil then
					resultingFirstChild = newFiber
				else
					previousNewFiber.sibling = newFiber
				end
				previousNewFiber = newFiber
			end

			newIdx += 1
		end

		if shouldTrackSideEffects then
			for _, child in existingChildren do
				deleteChild(returnFiber, child) -- inferred equivalent call
			end
		end

		return resultingFirstChild
	end

	local function reconcileChildrenIterator(returnFiber, currentFirstChild, newChildrenIterable, lanes, iteratorFn)
		if __DEV__ then
			if newChildrenIterable.entries == iteratorFn then
				if not didWarnAboutMaps then
					console.error(
						"Using Maps as children is not supported. Use an array of keyed ReactElements instead."
					)
				end

				didWarnAboutMaps = true
			end

			local newChildren = iteratorFn(newChildrenIterable)
			if newChildren then
				local knownKeys
				local step = newChildren.next()
				while not step.done do
					step = newChildren.next()
					local child = step.value
					knownKeys = warnOnInvalidKey(child, knownKeys, returnFiber)
				end
			end
		end

		local newChildren = iteratorFn(newChildrenIterable)

		local resultingFirstChild
		local previousNewFiber

		local oldFiber = currentFirstChild
		local lastPlacedIndex = 1
		local newIdx = 1

		local step = newChildren.next()
		while oldFiber ~= nil and not step.done do
			local nextOldFiber

			if newIdx < oldFiber.index then
				nextOldFiber = oldFiber
				oldFiber = nil
			else
				nextOldFiber = oldFiber.sibling
			end

			local newFiber = updateSlot(returnFiber, oldFiber, step.value, lanes, step.key)
			if newFiber == nil then
				if oldFiber ~= nil then
					break
				end
				oldFiber = nextOldFiber
				break
			elseif shouldTrackSideEffects and oldFiber and newFiber.alternate == nil then
				deleteChild(returnFiber, oldFiber) -- inferred equivalent call
			end

			lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
			if previousNewFiber == nil then
				resultingFirstChild = newFiber
			else
				previousNewFiber.sibling = newFiber
			end
			previousNewFiber = newFiber
			oldFiber = nextOldFiber

			newIdx += 1
			step = newChildren.next()
		end

		if step.done then
			deleteRemainingChildren(returnFiber, oldFiber) -- inferred equivalent call

			return resultingFirstChild
		end

		if oldFiber == nil then
			while not step.done do
				local newFiber = createChild(returnFiber, step.value, lanes, step.key)
				if newFiber ~= nil then
					lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
					if previousNewFiber == nil then
						resultingFirstChild = newFiber
					else
						previousNewFiber.sibling = newFiber
					end
					previousNewFiber = newFiber
				end
				newIdx += 1
				step = newChildren.next()
			end
			return resultingFirstChild
		end

		local existingChildren

		while not step.done do
			if not existingChildren then
				existingChildren = mapRemainingChildren(returnFiber, oldFiber)
			end
			local newFiber = updateFromMap(
				existingChildren,
				returnFiber,
				newIdx,
				step.value,
				lanes,
				step.key
			)
			if newFiber ~= nil then
				if shouldTrackSideEffects and newFiber.alternate ~= nil then
					if newFiber.key == nil then
						existingChildren[newIdx] = nil
					else
						existingChildren[newFiber.key] = nil
					end
				end

				lastPlacedIndex = placeChild(newFiber, lastPlacedIndex, newIdx) -- inferred equivalent call
				if previousNewFiber == nil then
					resultingFirstChild = newFiber
				else
					previousNewFiber.sibling = newFiber
				end
				previousNewFiber = newFiber
			end

			newIdx += 1
			step = newChildren.next()
		end

		if shouldTrackSideEffects then
			for _, child in existingChildren do
				deleteChild(returnFiber, child) -- inferred equivalent call
			end
		end

		return resultingFirstChild
	end

	local function reconcileSingleTextNode(returnFiber, currentFirstChild, textContent: string, lanes)
		if currentFirstChild ~= nil and currentFirstChild.tag == HostText then
			deleteRemainingChildren(returnFiber, currentFirstChild.sibling) -- inferred equivalent call
			local existing = useFiber(currentFirstChild, textContent) -- inferred equivalent call
			existing.return_ = returnFiber
			return existing
		end
		deleteRemainingChildren(returnFiber, currentFirstChild) -- inferred equivalent call

		local created = createFiberFromText(textContent, returnFiber.mode, lanes)
		created.return_ = returnFiber
		return created
	end

	local function reconcileSingleElement(returnFiber, currentFirstChild, element, lanes)
		local key = element.key
		local child = currentFirstChild
		while child ~= nil do
			if child.key == key then
				if child.tag == Fragment then
					if element.type == REACT_FRAGMENT_TYPE then
						deleteRemainingChildren(returnFiber, child.sibling) -- inferred equivalent call
						local existing = useFiber(child, element.props.children) -- inferred equivalent call
						existing.return_ = returnFiber
						if __DEV__ then
							existing._debugSource = element._source
							existing._debugOwner = element._owner
						end
						return existing
					end
				elseif
					child.elementType == element.type
					or __DEV__ and isCompatibleFamilyForHotReloading(child, element)
				then
					deleteRemainingChildren(returnFiber, child.sibling) -- inferred equivalent call
					local existing = useFiber(child, element.props) -- inferred equivalent call
					if ReactFeatureFlags.enableWorkLoopTrims then
						local ref = coerceRef(returnFiber, child, element)
						if ref ~= nil or existing.ref ~= nil then
							existing.ref = ref
						end
					else
						existing.ref = coerceRef(returnFiber, child, element)
					end
					existing.return_ = returnFiber
					if __DEV__ then
						existing._debugSource = element._source
						existing._debugOwner = element._owner
					end
					return existing
				end
				deleteRemainingChildren(returnFiber, child) -- inferred equivalent call
				break
			end

			deleteChild(returnFiber, child) -- inferred equivalent call
			child = child.sibling
		end

		if element.type == REACT_FRAGMENT_TYPE then
			local created = createFiberFromFragment(
				element.props.children,
				returnFiber.mode,
				lanes,
				element.key
			)
			created.return_ = returnFiber
			return created
		end
		local created = createFiberFromElement(element, returnFiber.mode, lanes)
		created.ref = coerceRef(returnFiber, currentFirstChild, element)
		created.return_ = returnFiber
		return created
	end

	local function reconcileSinglePortal(returnFiber, currentFirstChild, portal, lanes)
		local key = portal.key
		local child = currentFirstChild
		while child ~= nil do
			if child.key == key then
				if
					child.tag == HostPortal
					and child.stateNode.containerInfo == portal.containerInfo
					and child.stateNode.implementation == portal.implementation
				then
					deleteRemainingChildren(returnFiber, child.sibling) -- inferred equivalent call
					local existing = useFiber(child, portal.children or {}) -- inferred equivalent call
					existing.return_ = returnFiber
					return existing
				end
				deleteRemainingChildren(returnFiber, child) -- inferred equivalent call
				break
			end

			deleteChild(returnFiber, child) -- inferred equivalent call

			child = child.sibling
		end

		local created = createFiberFromPortal(portal, returnFiber.mode, lanes)
		created.return_ = returnFiber
		return created
	end

	local function reconcileChildFibers(returnFiber, currentFirstChild, newChild, lanes)
		local typeOfNewChild = type(newChild)

		local isUnkeyedTopLevelFragment = newChild ~= nil
			and typeOfNewChild == "table"
			and newChild.type == REACT_FRAGMENT_TYPE
			and newChild.key == nil
		if isUnkeyedTopLevelFragment then
			newChild = newChild.props.children
			typeOfNewChild = type(newChild)
		end
		local newChildIsArray = isArray(newChild)

		if newChild ~= nil and typeOfNewChild == "table" and not newChildIsArray then
			local newChildTypeof = newChild["$$typeof"]
			if newChildTypeof == REACT_ELEMENT_TYPE then
				local newFiber = reconcileSingleElement(
					returnFiber,
					currentFirstChild,
					newChild,
					lanes
				)
				placeSingleChild(newFiber) -- inferred equivalent call
				return newFiber
			elseif newChildTypeof == REACT_PORTAL_TYPE then
				local newFiber = reconcileSinglePortal(returnFiber, currentFirstChild, newChild, lanes)
				placeSingleChild(newFiber) -- inferred equivalent call
				return newFiber
			elseif newChildTypeof == REACT_LAZY_TYPE and enableLazyElements then
				local payload = newChild._payload
				local init = newChild._init

				return reconcileChildFibers(
					returnFiber,
					currentFirstChild,
					init(payload),
					lanes
				)
			end
		else
			if newChildIsArray then
				return reconcileChildrenArray(returnFiber, currentFirstChild, newChild, lanes)
			elseif typeOfNewChild == "string" or typeOfNewChild == "number" then
				local newFiber = reconcileSingleTextNode(
					returnFiber,
					currentFirstChild,
					tostring(newChild),
					lanes
				)
				placeSingleChild(newFiber) -- inferred equivalent call
				return newFiber
			end
		end

		local newChildIteratorFn = getIteratorFn(newChild)
		if newChildIteratorFn then
			return reconcileChildrenIterator(
				returnFiber,
				currentFirstChild,
				newChild,
				lanes,
				newChildIteratorFn
			)
		end

		if __DEV__ and typeOfNewChild == "function" then
			warnOnFunctionType(returnFiber) -- inferred equivalent call
		end

		return deleteRemainingChildren(returnFiber, currentFirstChild) -- inferred equivalent call
	end

	return reconcileChildFibers
end

New.reconcileChildFibers = ChildReconciler(true)
New.mountChildFibers = ChildReconciler(false)

function New.cloneChildFibers(current, workInProgress)
	if workInProgress.child == nil then
		return
	end

	local currentChild = workInProgress.child
	local newChild = createWorkInProgress(currentChild, currentChild.pendingProps)
	workInProgress.child = newChild

	newChild.return_ = workInProgress
	while currentChild.sibling ~= nil do
		currentChild = currentChild.sibling
		newChild.sibling = createWorkInProgress(currentChild, currentChild.pendingProps)

		newChild = newChild.sibling
		newChild.return_ = workInProgress
	end
	newChild.sibling = nil
end

function New.resetChildFibers(workInProgress, lanes)
	local child = workInProgress.child
	while child ~= nil do
		resetWorkInProgress(child, lanes)
		child = child.sibling
	end
end

return New