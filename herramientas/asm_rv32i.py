#!/usr/bin/env python3
"""Ensamblador minimo RV32I + modelo de referencia (golden model).

Uso: python3 asm_rv32i.py programa.s [salida_instructions.txt]

Genera IM/instructions.txt (1 byte en binario por linea, MSB primero) y
calcula el estado final esperado para comparar contra la simulacion VHDL.
"""
import re
import sys

R = {'add': (0, 0), 'sub': (0, 0x20), 'sll': (1, 0), 'slt': (2, 0), 'sltu': (3, 0),
     'xor': (4, 0), 'srl': (5, 0), 'sra': (5, 0x20), 'or': (6, 0), 'and': (7, 0)}
I = {'addi': 0, 'slti': 2, 'sltiu': 3, 'xori': 4, 'ori': 6, 'andi': 7}
SH = {'slli': (1, 0), 'srli': (5, 0), 'srai': (5, 0x20)}
L = {'lb': 0, 'lh': 1, 'lw': 2, 'lbu': 4, 'lhu': 5}
S = {'sb': 0, 'sh': 1, 'sw': 2}
B = {'beq': 0, 'bne': 1, 'blt': 4, 'bge': 5, 'bltu': 6, 'bgeu': 7}


def reg(t):
    return int(t.strip().lstrip('x'))


def num(t):
    return int(t.strip(), 0)


def enc(line):
    m, _, rest = line.strip().partition(' ')
    a = [x.strip() for x in rest.split(',')]
    if m in R:
        f3, f7 = R[m]
        rd, r1, r2 = map(reg, a)
        return f7 << 25 | r2 << 20 | r1 << 15 | f3 << 12 | rd << 7 | 0x33
    if m in I:
        rd, r1 = reg(a[0]), reg(a[1])
        im = num(a[2]) & 0xFFF
        return im << 20 | r1 << 15 | I[m] << 12 | rd << 7 | 0x13
    if m in SH:
        f3, f7 = SH[m]
        rd, r1 = reg(a[0]), reg(a[1])
        return f7 << 25 | (num(a[2]) & 31) << 20 | r1 << 15 | f3 << 12 | rd << 7 | 0x13
    if m in L:
        rd = reg(a[0])
        mo = re.match(r'(-?\w+)\((x\d+)\)', a[1])
        return (num(mo[1]) & 0xFFF) << 20 | reg(mo[2]) << 15 | L[m] << 12 | rd << 7 | 0x03
    if m in S:
        r2 = reg(a[0])
        mo = re.match(r'(-?\w+)\((x\d+)\)', a[1])
        im = num(mo[1]) & 0xFFF
        return (im >> 5) << 25 | r2 << 20 | reg(mo[2]) << 15 | S[m] << 12 | (im & 31) << 7 | 0x23
    if m in B:
        r1, r2 = reg(a[0]), reg(a[1])
        im = num(a[2]) & 0x1FFF
        return (((im >> 12) & 1) << 31 | ((im >> 5) & 63) << 25 | r2 << 20 | r1 << 15 |
                B[m] << 12 | ((im >> 1) & 15) << 8 | ((im >> 11) & 1) << 7 | 0x63)
    if m == 'lui':
        return (num(a[1]) & 0xFFFFF) << 12 | reg(a[0]) << 7 | 0x37
    if m == 'jal':
        im = num(a[1]) & 0x1FFFFF
        return (((im >> 20) & 1) << 31 | ((im >> 1) & 0x3FF) << 21 | ((im >> 11) & 1) << 20 |
                ((im >> 12) & 0xFF) << 12 | reg(a[0]) << 7 | 0x6F)
    raise ValueError('instruccion no soportada: ' + line)


def s32(v):
    v &= 0xFFFFFFFF
    return v - (1 << 32) if v >> 31 else v


def sx(v, bits):
    return v - (1 << bits) if v >> (bits - 1) else v


def run(words, maxsteps=500):
    x = [0] * 32
    mem = bytearray(1024)
    pc = 0
    trace = []
    for step in range(maxsteps):
        w = words[pc // 4]
        op = w & 0x7F
        rd = (w >> 7) & 31
        f3 = (w >> 12) & 7
        r1 = (w >> 15) & 31
        r2 = (w >> 20) & 31
        f7 = w >> 25
        a, b = x[r1], x[r2]
        npc = pc + 4
        wr = None
        if op == 0x33:
            sh = b & 31
            wr = {0: (a - b if f7 else a + b), 1: a << sh, 2: int(s32(a) < s32(b)),
                  3: int(a < b), 4: a ^ b, 5: (s32(a) >> sh if f7 else a >> sh),
                  6: a | b, 7: a & b}[f3]
        elif op == 0x13:
            im = sx(w >> 20, 12)
            sh = im & 31
            wr = {0: a + im, 1: a << sh, 2: int(s32(a) < im), 3: int(a < (im & 0xFFFFFFFF)),
                  4: a ^ (im & 0xFFFFFFFF), 5: (s32(a) >> sh if (w >> 30) & 1 else a >> sh),
                  6: a | (im & 0xFFFFFFFF), 7: a & (im & 0xFFFFFFFF)}[f3]
        elif op == 0x03:
            ad = (a + sx(w >> 20, 12)) & 0x3FF
            v = sum(mem[(ad + i) & 0x3FF] << (8 * i) for i in range(4))
            wr = {0: sx(v & 0xFF, 8), 1: sx(v & 0xFFFF, 16), 2: v,
                  4: v & 0xFF, 5: v & 0xFFFF}[f3]
        elif op == 0x23:
            im = sx(((w >> 25) << 5) | ((w >> 7) & 31), 12)
            ad = (a + im) & 0x3FF
            for i in range({0: 1, 1: 2, 2: 4}[f3]):
                mem[(ad + i) & 0x3FF] = (b >> (8 * i)) & 0xFF
        elif op == 0x63:
            im = sx(((w >> 31) << 12) | (((w >> 7) & 1) << 11) |
                    (((w >> 25) & 63) << 5) | (((w >> 8) & 15) << 1), 13)
            t = {0: a == b, 1: a != b, 4: s32(a) < s32(b), 5: s32(a) >= s32(b),
                 6: a < b, 7: a >= b}[f3]
            if t:
                npc = pc + im
        elif op == 0x37:
            wr = w & 0xFFFFF000
        elif op == 0x6F:
            im = sx(((w >> 31) << 20) | (((w >> 12) & 0xFF) << 12) |
                    (((w >> 20) & 1) << 11) | (((w >> 21) & 0x3FF) << 1), 21)
            wr = pc + 4
            npc = pc + im
        if wr is not None and rd != 0:
            x[rd] = wr & 0xFFFFFFFF
        trace.append((step, pc, w, rd if (wr is not None and rd) else None,
                      x[rd] if (wr is not None and rd) else None))
        if npc == pc:
            break
        pc = npc
    return x, mem, trace


def load_program(path):
    src = open(path).read().splitlines()
    prog = [l.split('#')[0].strip() for l in src]
    return [l for l in prog if l]


if __name__ == '__main__':
    prog = load_program(sys.argv[1])
    words = [enc(l) for l in prog]
    if len(sys.argv) > 2:
        with open(sys.argv[2], 'w') as f:
            for w in words:
                for sh in (24, 16, 8, 0):
                    f.write(format((w >> sh) & 0xFF, '08b') + '\n')
    x, mem, tr = run(words)
    for i, (l, w) in enumerate(zip(prog, words)):
        print(f'{4 * i:02X}: {w:08X}  {l}')
    print('instrucciones ejecutadas hasta el halt:', len(tr))
    for i, v in enumerate(x):
        if v:
            print(f'x{i} = 0x{v:08X}')
    print('mem[0:16] =', mem[:16].hex(' '))
