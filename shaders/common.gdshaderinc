#define _MULm4v3(_m4, _v3, _w) ((_m4 * vec4(_v3, _w)).xyz)
#define MUL0(_m4, _v3) _MULm4v3(_m4, _v3, 0.0)
#define MUL1(_m4, _v3) _MULm4v3(_m4, _v3, 1.0)