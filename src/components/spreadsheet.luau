local events = require("../events")
local stylesheets = require("../stylesheets")
local define_styles = require("../stylesheets/define_styles")
local create = require("../util/create")
local widget_registrar = require("../widget_registrar")

local rule = define_styles.rule

stylesheets.append_sheet({
	rule(".nx_table Frame")({}),
})

local spreadsheet = widget_registrar.register(
	"nx_spreadsheet",
	{
		set_initial_row = events.event((nil :: any) :: events.SerdeNoDiff<number>),
	},
	(nil :: any) :: widget_registrar.Serde<{
			keys: { string },
			from: number,
			columns: { { [number]: string } },
		}>
)

return spreadsheet.construct(function(
	props: {
		visible_rows: number,
		keys: { string },
		columns: { { [number]: string } },
	},
	scope,
	events
)
	local initial_row, set_initial_row = scope.get_state(1)
	local rows = scope.get_state({})

	local idx = events.set_initial_row:poll()
	if idx then
		initial_row = set_initial_row(idx)
	end

	local n = 0
	for i in props.keys do
		if rows[i] == nil then
			rows[i] = {}
		end

		for j = initial_row, initial_row + props.visible_rows - 1 do
			n += 1
			rows[i][n] = tostring(props.columns[i][j])
		end
	end

	return {
		keys = props.keys,
		from = initial_row,
		columns = rows :: { { [number]: string } },
	}, {}
end, function(scope, events, parent)
	local keys = create("Frame")({
		Name = "keys",
	})
	local items = create("ScrollingFrame")({
		Name = "items",
	})

	local stored_sizes = {}
	local stored_keys = {}
	local function create_key(idx: number)
		if stored_keys[idx] then
			return
		end

		local key = create("TextLabel")({
			Name = `key:{idx}`,
			LayoutOrder = idx,
			tags = { "key", "nx_label" },
		})

		stored_keys[idx] = key
		key.Parent = keys
	end

	return create("Frame")({
		Name = scope.key,
		tags = { "nx_table" },

		keys,

		create("ScrollingFrame")({
			Name = "items",
		}),
	}),
		nil
end)
