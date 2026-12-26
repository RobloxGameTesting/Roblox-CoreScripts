local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Types = require(RecycledInlineLayout.Types)
local flatten = require(RecycledInlineLayout.Layout.flatten)
local merge = require(RecycledInlineLayout.Layout.merge)

local function sizeOf(leaf, p, p2) -- 3 equivalent calls inferred from this helper
	local definition = leaf.definition
	if definition.split == nil and p2.reportedSize ~= nil then
		local reportedSize = p2.reportedSize(leaf.key, p)
		if reportedSize ~= nil then
			return reportedSize
		end
	end
	return definition.measure(p, p2)
end

local function closeRow(row, p)
	local rawWidth = 0
	for _, v in row.pending do
		rawWidth += v.size.X
	end
	row.rawWidth = rawWidth
	local entry = row.pending[#row.pending]
	if entry ~= nil and entry.leaf.definition.trimEnd ~= nil then
		local props = entry.leaf.definition.trimEnd(entry.props)
		if props ~= entry.props then
			entry.props = props
			entry.size = sizeOf(entry.leaf, props, p) -- inferred equivalent call
		end
	end
	local width, height = 0, 0
	for _, v in row.pending do
		width += v.size.X
		height = math.max(height, v.size.Y)
	end
	row.width = width
	row.height = height
end

local function alignOffset(horizontalAlignment, p: number, width: number): number -- 1 equivalent call inferred from this helper
	if horizontalAlignment == Enum.HorizontalAlignment.Center then
		return (p - width) / 2
	elseif horizontalAlignment == Enum.HorizontalAlignment.Right then
		return p - width
	end
	return 0
end

local function breakIntoRows(list, p: number, p2)
	local rows = {}
	local row = { pending = {}, width = 0, height = 0, rawWidth = 0 }
	local wrapped = false
	local v = p
	local v2 = false
	local count = 0
	local v3 = #list * 16 + 1000

	local function flushRow(flag: boolean)
		closeRow(row, p2)
		table.insert(rows, row)
		row = { pending = {}, width = 0, height = 0, rawWidth = 0 }
		v = p
		v2 = flag
		wrapped = wrapped or flag
	end

	local function push(leaf, props, size: Vector2, index: number) -- 3 equivalent calls inferred from this helper
		table.insert(row.pending, { leaf = leaf, props = props, size = size, index = index })
		v -= size.X
	end

	for _, leaf in list do
		if leaf.type == "HardBreak" then
			flushRow(false)
		else
			local definition = leaf.definition
			local props = leaf.props
			local count2 = 0

			while props ~= nil and count < v3 do
				count += 1
				if #row.pending == 0 and v2 and definition.trimStart ~= nil then
					props = definition.trimStart(props)
					if props == nil then
						break
					end
				end
				local props2 = props
				local size = sizeOf(leaf, props2, p2) -- inferred equivalent call
				if v >= size.X then
					push(leaf, props2, size, count2 + 1) -- inferred equivalent call
					break
				end

				if definition.split ~= nil then
					local parts, v4 = definition.split(props2, v, false, p2)
					local measured = definition.measure(parts, p2)
					if v4 ~= nil and v >= measured.X then
						count2 += 1
						push(leaf, parts, measured, count2) -- inferred equivalent call
						props = v4
						flushRow(true)
						continue
					end
				end

				if #row.pending == 0 then
					local currentProps = props2
					local v4
					if definition.split ~= nil and definition.canForceSplit then
						currentProps, v4 = definition.split(props2, v, true, p2)
					end
					count2 += 1
					push(leaf, currentProps, sizeOf(leaf, currentProps, p2), count2) -- inferred equivalent call
					props = v4
				end
				flushRow(true)
			end
		end
	end
	if #row.pending > 0 then
		closeRow(row, p2)
		table.insert(rows, row)
	end
	return { rows = rows, wrapped = wrapped }
end

local function layout(list, p: number, data, p2)
	local horizontalAlignment = data.HorizontalAlignment or Enum.HorizontalAlignment.Left
	local verticalPadding = data.VerticalPadding or 0
	local v = if p > 0 then breakIntoRows(list, p, p2) else { rows = {}, wrapped = false }
	local rows = v.rows
	if data.mergeText then
		for _, row in rows do
			row.pending = merge(row.pending, p2)
			local width = 0
			for _, v2 in row.pending do
				width += v2.size.X
			end
			row.width = width
		end
	end
	local contentWidth, naturalWidth = 0, 0
	for _, row in rows do
		contentWidth = math.max(contentWidth, row.width)
		naturalWidth = math.max(naturalWidth, row.rawWidth)
	end

	local v2 = if data.fitContent then contentWidth else p

	local fragments = {}

	local dict = {}
	local list2 = {}
	local height = 0

	for i, row in rows do
		if i > 1 then
			height += verticalPadding
		end
		local x = alignOffset(horizontalAlignment, v2, row.width) -- inferred equivalent call
		local dict2 = {}
		local spans = {}

		for _, v3 in row.pending do
			local vector2 = Vector2.new(x, height + (row.height - v3.size.Y) / 2)
			table.insert(fragments, {
				key = `{v3.leaf.key}#{v3.index}`,
				leafKey = v3.leaf.key,
				definition = v3.leaf.definition,
				props = v3.props,
				spans = v3.leaf.spans,
				position = vector2,
				size = v3.size,
			})

			local members = v3.members or { v3 }
			local v4 = if v3.members then v3.size.X / math.max(v3.membersWidth or 1, 1) else 1
			local minX = x
			for _, member in members do
				local product = member.size.X * v4
				for _, span in member.leaf.spans do
					if span.definition.decoration == nil then
						continue
					end
					local entry = dict2[span.key]
					if entry == nil then
						dict2[span.key] = { minX = minX, maxX = minX + product }
						table.insert(spans, span)
					else
						entry.maxX = minX + product
					end
				end
				minX += product
			end
			x += v3.size.X
		end

		for _, span in spans do
			local entry = dict2[span.key]
			local v3 = dict[span.key]
			if v3 == nil then
				v3 = { span = span, rows = {} }
				dict[span.key] = v3
				table.insert(list2, span.key)
			end
			table.insert(v3.rows, {
				position = Vector2.new(entry.minX, height),
				size = Vector2.new(entry.maxX - entry.minX, row.height),
			})
		end

		height += row.height
	end

	local decorations = {}
	for _, key in list2 do
		local entry = dict[key]
		local decoration = entry.span.definition.decoration
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		for _, row in entry.rows do
			minX = math.min(minX, row.position.X)
			minY = math.min(minY, row.position.Y)
			maxX = math.max(maxX, row.position.X + row.size.X)
			maxY = math.max(maxY, row.position.Y + row.size.Y)
		end
		local vector2 = Vector2.new(minX, minY)
		local rows2 = table.create(#entry.rows)
		for k, row in entry.rows do
			rows2[k] = { position = row.position - vector2, size = row.size }
		end
		table.insert(decorations, {
			key = key,
			span = entry.span,
			definition = decoration,
			position = vector2,
			size = Vector2.new(maxX - minX, maxY - minY),
			rows = rows2,
		})
	end

	return {
		fragments = fragments,
		decorations = decorations,
		height = height,
		contentWidth = contentWidth,
		wrapped = v.wrapped,
		naturalWidth = naturalWidth,
	}
end

return layout