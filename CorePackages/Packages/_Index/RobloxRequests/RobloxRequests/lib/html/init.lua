local function rine(list) -- 1 equivalent call inferred from this helper
	return list and #list > 0 and list
end
local function rit(p)
	return type(p) == "table" and p
end

local function dont_crash(): boolean -- 3 equivalent calls inferred from this helper
	if math.random() <= 0.004 then
		wait()
	end

	return true
end

local function fn() end
local function _(text)
	return string.gsub(text, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
end
local tostring = tostring
local char = string.char
local list = {}

local fn2 = list.silent and fn or function(text, text2, ...)
	local text3 = (" [%s] "):format(text:upper())
	print("[HTMLParser]" .. text3 .. text2:format(...) .. (list.nonl or "\n"))
end

local fn3 = list.noerr and fn or function(p, ...)
	fn2("e", p, ...)
end

if not list.noout or not fn then
	local function _(p, ...)
		fn2("i", p, ...)
	end
end
local fn4 = list.debug and function(text, ...)
	fn2("d", text:gsub("#LINE#", tostring(fn(3))), ...)
end or fn

local ElementNode = require(script.ElementNode)
local voidelements = require(script.voidelements)

local Html = {}

function Html.parse(p, p2, page_url)
	local v = rine(list) or {} or {} -- inferred equivalent call
	v.looplimit = v.looplimit or 100_000_000

	local text = tostring(p)
	local v2 = p2 or v.looplimit or 100_000_000
	local flag = false

	if not v.keep_comments then
		text = text:gsub("<!%-%-.-%-%->", "")
	end

	local dict = ({})

	if not v.keep_danger_placeholders then
		local sumSet = {}
		local sum = 0
		repeat
			local text2 = char(sum)
			if text:match(text2) then
				fn4("[FindPH]:#LINE# Text contains this byte! || i=%d", sum)
			elseif dict["<"] and dict[">"] then
				fn4("[FindPH]:#LINE# Done!", sum)
				break
			else
				if sumSet[sum] then
					fn4("[FindPH]:#LINE# Busy! || i=%d", sum)
				else
					if not dict["<"] then
						dict["<"] = text2
					elseif not dict[">"] then
						dict[">"] = text2
					end
					sumSet[sum] = true
					fn4(
						"c:{%s}||cc:{%d}||tpr[c]:{%s}",
						tostring(c),
						text2:byte(),
						tostring(dict[c])
					)
					fn4("busy[i]:{%s},i:{%d}", tostring(sumSet[sum]), sum)
					fn4("[FindPH]:#LINE# Success! || i=%d", sum)
				end

				fn4(
					"c:{%s}||cc:{%d}||tpr[c]:{%s}",
					c,
					text2:byte(),
					tostring(dict[c])
				)
				fn4("%s", tostring(sumSet[sum]))
			end

			local v3 = 1
			if sum == 31 then
				v3 = 96
			end
			sum += v3
		until sum == 255

		if dict["<"] and dict[">"] then
			fn4(
				"[FindPH]:#LINE# Found! || '<'=%d, '>'=%d",
				dict["<"]:byte(),
				dict[">"]:byte()
			)
		else
			fn3(
				"Impossible to find at least two unused byte codes in this HTML-code. We need it to escape bracket-contained placeholders inside tags."
			)
			fn3(
				"Consider enabling 'keep_danger_placeholders' option (to silence this error, if parser wasn't failed with current HTML-code) or manually replace few random bytes, to free up the codes."
			)
		end

		local function g(key, ...): string
			local args = { ... }
			local arg = args[key]
			args[key] = args[key]:gsub("(.)", dict)
			if args[key] ~= arg then
				flag = true
				fn4("[g]:#LINE# orig: %s", tostring(arg))
				fn4("[g]:#LINE# replaced: %s", tostring(args[key]))
			end
			fn4(
				"[g]:#LINE# called, id: %s, arg[id]: %s, args { " .. ("{%s}, "):rep(#args):gsub(", $", "") .. " }",
				key,
				args[key],
				...
			)
			fn4("[g]:#LINE# concat(arg): %s", table.concat(args))
			return table.concat(args)
		end

		text = text:gsub("(=[%s]-)(%b'')", function(...) return g(2, ...) end)
			:gsub('(=[%s]-)(%b"")', function(...) return g(2, ...) end)
			:gsub("(<" .. (v.tpl_skip_pattern or "[^!]") .. ")([^>]+)" .. "(>)", function(...)
				return g(2, ...)
			end)
			:gsub(
				"(" .. (dict["<"] or "__FAILED__") .. ")(" .. (v.tpl_marker_pattern or "[^%w%s]") .. ")([%g%s]-)"
					.. "(%2)(>)"
					.. "([^>]*>)",
				function(...) return g(5, ...) end
			)
	end

	local count = 0
	local result = ElementNode:new(count, tostring(text))
	result.page_url = page_url
	local v3 = result
	local flag2 = true
	local finish = 1
	local dict2 = {}

	while dont_crash() do -- inferred equivalent call
		if count == v2 then
			fn3(
				"Main loop reached loop limit (%d). Consider either increasing it or checking HTML-code for syntax errors",
				v2
			)
			break
		end

		local start, match
		start, finish, match = result._text:find("<([%w-]+)[^>]*>", finish)
		fn4(
			"[MainLoop]:#LINE# openstart=%s || tpos=%s || name=%s",
			tostring(start),
			tostring(finish),
			tostring(match)
		)

		if not match then
			break
		end

		count += 1
		local v4 = ElementNode:new(
			count,
			tostring(match),
			v3 or {},
			flag2,
			start,
			finish
		)
		v4.page_url = page_url
		v3 = v4
		local v5
		local gettext = v4:gettext()
		local finish2 = 1

		while dont_crash() do -- inferred equivalent call
			if v5 == v2 then
				fn3(
					"Tag parsing loop reached loop limit (%d). Consider either increasing it or checking HTML-code for syntax errors",
					v2
				)
				break
			end
			local v6

			local start2, finish3, match2, _, match3, v7, v8 = gettext:find(
				"%s+([^%s=/>]+)([%s]-)(=?)([%s]-)(['\"]?)",
				finish2
			)
			finish2 = finish3

			fn4(
				"[TagLoop]:#LINE# start=%s || apos=%s || k=%s || zsp='%s' || eq='%s', quote=[%s]",
				tostring(start2),
				tostring(finish2),
				tostring(match2),
				tostring(v7),
				tostring(match3),
				tostring(v8)
			)
			if not match2 or match2 == "/>" or match2 == ">" then
				break
			end

			if match3 == "=" then
				local text2 = "=([^%s>]*)"
				if v8 ~= "" then
					text2 = v8 .. "([^" .. v8 .. "]*)" .. v8
				end
				local start3
				start3, finish2, v6 = gettext:find(text2, finish2)
				fn4(
					"[TagLoop]:#LINE# start=%s || apos=%s || v=%s || pattern=%s",
					tostring(start3),
					tostring(finish2),
					tostring(v6),
					tostring(text2)
				)
			end
			v6 = v6 or ""
			if flag then
				for k, v9 in pairs(dict) do
					v6 = v6:gsub(v9, k)
					fn4("[TagLoop]:#LINE# rv=%s || rk=%s", tostring(v9), tostring(k))
				end
			end

			fn4("[TagLoop]:#LINE# k=%s || v=%s", tostring(match2), tostring(v6))
			v4:addattribute(match2, v6)
			v5 = (v5 or 0) + 1
		end

		if voidelements[v4.name:lower()] then
			flag2 = false
			v4:close()
		else
			dict2[v4.name] = dict2[v4.name] or {}
			table.insert(dict2[v4.name], v4)
		end

		local finish3 = finish
		local v6
		while dont_crash() do -- inferred equivalent call
			if v6 == v2 then
				fn3(
					"Tag closing loop reached loop limit (%d). Consider either increasing it or checking HTML-code for syntax errors",
					v2
				)
				break
			end

			local start2, match2, match3
			start2, finish3, match2, match3 = result._text:find("[^<]*<(/?)([%w-]+)", finish3)
			fn4(
				"[TagCloseLoop]:#LINE# closestart=%s || closeend=%s || closing=%s || closename=%s",
				tostring(start2),
				tostring(finish3),
				tostring(match2),
				tostring(match3)
			)
			if not match2 or match2 == "" then
				break
			end

			v4 = table.remove(dict2[match3] or {}) or v4
			start2 = result._text:find("<", start2)
			fn4("[TagCloseLoop]:#LINE# closestart=%s", tostring(start2))
			v4:close(start2, finish3 + 1)
			v3 = v4.parent
			flag2 = true
			v6 = (v6 or 0) + 1
		end
	end
	if flag then
		fn4("tpl")
		for k, v4 in pairs(dict) do
			result._text = result._text:gsub(v4, k)
		end
	end
	return result
end

return Html