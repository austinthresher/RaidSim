@tool
class_name Colors

static var waymark_red = Color(0.93, 0.30, 0.27).lightened(0.1)
static var waymark_yellow = Color.GOLD
static var waymark_blue = Color.DODGER_BLUE.lightened(0.1)
static var waymark_purple = Color.MEDIUM_PURPLE.lerp(Color.PURPLE, 0.5)

static var nameplate_dps = Color(1.0, 0.52, 0.52)
static var nameplate_dps_outline = Color(0.16, 0.06, 0.06)
static var nameplate_tank = Color(0.52, 1.0, 1.0)
static var nameplate_tank_outline = Color(0.06, 0.16, 0.16)
static var nameplate_healer = Color(0.61, 1.0, 0.52)
static var nameplate_healer_outline = Color(0.06, 0.16, 0.09)
static var nameplate_enemy = Color.YELLOW
static var nameplate_enemy_outline = Color.ORANGE.darkened(0.5)
static var nameplate_dead = Color.DIM_GRAY
static var nameplate_dead_outline = Color.DIM_GRAY.darkened(0.5)

static var status_removed = Color.GRAY
static var status_removed_outline = Color.DIM_GRAY.darkened(0.5)
static var status_buff = Color.LIGHT_GREEN.lightened(1.0)
static var status_buff_outline = Color.FOREST_GREEN
static var status_debuff = Color.RED.lightened(1.0)
static var status_debuff_outline = Color.FIREBRICK

static var role_dps = Color.FIREBRICK.lightened(0.2)
static var role_tank = Color.ROYAL_BLUE
static var role_healer = Color.WEB_GREEN.lightened(0.2)
