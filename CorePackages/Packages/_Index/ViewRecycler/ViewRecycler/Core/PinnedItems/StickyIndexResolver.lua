local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local ItemSequence = require(ViewRecycler.Core.Virtualizer.ItemSequence)
local Types = require(ViewRecycler.Core.Types)

local function createStickyIndexResolver(p, callback)
	local v = p
	local fn = callback
	local v2
	local flag = true

	local function applyShift(state, amount: number) -- 6 equivalent calls inferred from this helper
		if state ~= nil then
			state.index += amount
			state.lazy += amount
		end
	end

	local function push(state) -- 11 equivalent calls inferred from this helper
		local lazy = state.lazy
		if lazy ~= 0 then
			applyShift(state.left, lazy) -- inferred equivalent call
			applyShift(state.right, lazy) -- inferred equivalent call
			state.lazy = 0
		end
	end

	local function height(p) -- 10 equivalent calls inferred from this helper
		return if p == nil then 0 else p.height
	end

	local function updateHeight(state) -- 8 equivalent calls inferred from this helper
		state.height = math.max(height(state.left), height(state.right)) + 1 -- inferred equivalent call
	end

	local function rotateLeft(left) -- 2 equivalent calls inferred from this helper
		local right = left.right
		push(left) -- inferred equivalent call
		push(right) -- inferred equivalent call
		left.right = right.left
		right.left = left
		updateHeight(left) -- inferred equivalent call
		updateHeight(right) -- inferred equivalent call
		return right
	end

	local function rotateRight(right) -- 2 equivalent calls inferred from this helper
		local left = right.left
		push(right) -- inferred equivalent call
		push(left) -- inferred equivalent call
		right.left = left.right
		left.right = right
		updateHeight(right) -- inferred equivalent call
		updateHeight(left) -- inferred equivalent call
		return left
	end

	local function balance(state)
		updateHeight(state) -- inferred equivalent call
		local difference = height(state.left) - height(state.right) -- inferred equivalent call
		if difference > 1 then
			local left = state.left
			push(left) -- inferred equivalent call
			if height(left.left) < height(left.right) then -- inferred equivalent call
				state.left = rotateLeft(left) -- inferred equivalent call
			end

			return rotateRight(state) -- inferred equivalent call
		elseif difference < -1 then
			local right = state.right
			push(right) -- inferred equivalent call
			if height(right.right) < height(right.left) then -- inferred equivalent call
				state.right = rotateRight(right) -- inferred equivalent call
			end

			return rotateLeft(state) -- inferred equivalent call
		end

		return state
	end

	local function fn2(left, state, right)
		local height2 = height(left) -- inferred equivalent call
		local height3 = height(right) -- inferred equivalent call
		if height2 > height3 + 1 then
			push(left) -- inferred equivalent call

			left.right = fn2(left.right, state, right)
			return balance(left)
		elseif height3 > height2 + 1 then
			push(right) -- inferred equivalent call

			right.left = fn2(left, state, right.left)
			return balance(right)
		end
		state.left = left
		state.right = right
		state.lazy = 0
		updateHeight(state) -- inferred equivalent call
		return state
	end

	local function split(node, p: number)
		if node == nil then
			return nil, nil
		end
		push(node) -- inferred equivalent call
		if node.index < p then
			local right, v = split(node.right, p)
			local left = node.left
			node.left = nil
			node.right = nil
			return fn2(left, node, right), v
		end
		local v, left = split(node.left, p)
		local right = node.right
		node.left = nil
		node.right = nil
		return v, fn2(left, node, right)
	end

	local function removeFirst(node) -- 1 equivalent call inferred from this helper
		push(node) -- inferred equivalent call
		if node.left == nil then
			local right = node.right
			node.right = nil
			updateHeight(node) -- inferred equivalent call
			return right, node
		end
		local left, v = removeFirst(node.left)
		node.left = left
		return balance(node), v
	end

	local function join(left, node) -- 9 equivalent calls inferred from this helper
		if left == nil then
			return node
		elseif node == nil then
			return left
		end
		local right, state = removeFirst(node) -- inferred equivalent call
		return fn2(left, state, right)
	end

	local function newNode(index: number) -- 1 equivalent call inferred from this helper
		return {
			index = index,
			height = 1,
			lazy = 0,
			left = nil,
			right = nil,
		}
	end

	local function buildBalanced(list, p: number, len: number)
		if p > len then
			return nil
		end
		local midpoint = math.floor((p + len) / 2)
		local state = newNode(list[midpoint]) -- inferred equivalent call
		state.left = buildBalanced(list, p, midpoint - 1)
		state.right = buildBalanced(list, midpoint + 1, len)
		updateHeight(state) -- inferred equivalent call
		return state
	end

	local function rebuild()
		local list = {}
		if fn ~= nil then
			for i = 1, v.getItemCount() do
				local itemKey = v.getItemKey(i)
				if fn(itemKey) then
					table.insert(list, i)
				end
			end
		end
		v2 = buildBalanced(list, 1, #list)
		flag = false
	end

	local function resolveActive(callback)
		if flag then
			rebuild()
		end
		local index
		local index2
		local v = v2
		while v ~= nil do
			push(v) -- inferred equivalent call
			if callback(v.index) then
				index = v.index
				v = v.right
			else
				index2 = v.index
				v = v.left
			end
		end
		return index, index2
	end

	return {
		setPredicate = function(predicate): boolean
			if fn ~= predicate then
				fn = predicate
				flag = true
				return true
			end
			return false
		end,
		setItemSequence = function(itemSequence)
			if v ~= itemSequence then
				v = itemSequence
				flag = true
			end
		end,
		applyDataSourceChange = function(p)
			if flag or fn == nil then
				return
			end
			for _, change in p.changes do
				if change.type == DataSourceChangeType.Reset or change.type == DataSourceChangeType.Reorder then
					flag = true
					return
				elseif change.type == DataSourceChangeType.Insert then
					local index = change.index
					local len = #change.keys
					local left, state = split(v2, index)
					applyShift(state, len) -- inferred equivalent call
					local list = {}
					for i, key in change.keys do
						if fn(key) then
							table.insert(list, index + i - 1)
						end
					end
					local balanced = buildBalanced(list, 1, #list)
					v2 = join(join(left, balanced), state) -- inferred equivalent call
				elseif change.type == DataSourceChangeType.Remove then
					local index = change.index
					local v = index + #change.keys - 1
					local left, node = split(v2, index)
					local _, state = split(node, v + 1)
					applyShift(state, -#change.keys) -- inferred equivalent call
					v2 = join(left, state) -- inferred equivalent call
				elseif change.type == DataSourceChangeType.Move then
					local fromIndex = change.fromIndex
					local toIndex = change.toIndex
					if fromIndex < toIndex then
						local left, node = split(v2, fromIndex)
						local node2, node3 = split(node, fromIndex + 1)
						local state, node4 = split(node3, toIndex + 1)
						applyShift(state, -1) -- inferred equivalent call
						if node2 ~= nil then
							node2.index = toIndex
						end
						v2 = join(join(join(left, state), node2), node4) -- inferred equivalent call
					else
						local left, node = split(v2, toIndex)
						local state, node2 = split(node, fromIndex)
						local node3, node4 = split(node2, fromIndex + 1)
						applyShift(state, 1) -- inferred equivalent call
						if node3 ~= nil then
							node3.index = toIndex
						end
						v2 = join(join(join(left, node3), state), node4) -- inferred equivalent call
					end
				end
			end
		end,
		resolveActive = resolveActive,
	}
end

return createStickyIndexResolver