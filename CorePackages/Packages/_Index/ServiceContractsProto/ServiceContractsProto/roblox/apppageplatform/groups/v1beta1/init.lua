local proto = require(script.Parent.Parent.Parent.Parent.proto)

local group_header_page = require(script.group_header_page)
local group_members_page = require(script.group_members_page)
local group_overview_page = require(script.group_overview_page)
local group_peek_page = require(script.group_peek_page)
local group_sidebar_page = require(script.group_sidebar_page)
local group_sidebar_section_page = require(script.group_sidebar_section_page)

return {
	group_header_page = group_header_page,
	group_members_page = group_members_page,
	group_overview_page = group_overview_page,
	group_peek_page = group_peek_page,
	group_sidebar_page = group_sidebar_page,
	group_sidebar_section_page = group_sidebar_section_page,
}