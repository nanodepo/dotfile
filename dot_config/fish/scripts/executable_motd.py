#!/usr/bin/env python3
# Баннер приветствия оболочки. Цвет задаётся ANSI-кодами: скрипт называет номер
# цвета, а значение приходит из группы [ansi] через палитру терминала.

import shutil

n="\u001B[0m"  # normal
z="\u001B[30m" # black
r="\u001B[31m" # red
g="\u001B[32m" # green
y="\u001B[33m" # yellow
b="\u001B[34m" # blue
p="\u001B[35m" # purple
a="\u001B[36m" # aqua
w="\u001B[37m" # white

def term_length(line: str) -> int:
    action = 'COUNT'
    counter = 0

    for char in line:
        if action == 'COUNT' and char == '\u001B':
            action = 'SKIP'
        elif action == 'SKIP' and char == 'm':
            action = 'COUNT'
        elif action == 'COUNT':
            counter += 1

    return counter


def get_term_width() -> int:
    return shutil.get_terminal_size((37, 0)).columns


def print_with_cut(line: str) -> None:
    line_length = get_term_width()

    action = 'PRINT'
    counter = 0
    for char in line:
        if action == 'PRINT' and char == '\u001B':
            action = 'SKIP'
        elif action == 'SKIP' and char == 'm':
            action = 'PRINT'
        elif action == 'PRINT':
            counter += 1

            if counter > line_length:
                break

        print(char, end='')

    print('')


def print_center(*lines: str) -> None:
    max_length = max(term_length(line) for line in lines)
    line_length = get_term_width()
    margin_left = ' ' * round((line_length - max_length) / 2)

    for line in lines:
        print_with_cut(margin_left + line)


def print_top_padding() -> None:
    for _ in range(4):
        print()

def show_banner() -> None:
    print_center(
        f"{z}                {b}.{z}                                            {b}.{z}             ",
        f"{z}     {a}*{z}   {b}{b}.{z}{z}                  {b}.{z}              {b}.{z}        {b}.{z}   {a}*{z}         {y},-,-.{z}   ",
        f"{z}  {b}.{z}         {b}.{z}                     {b}.{z}       {b}.{z}           {b}.{z}      {b}.{z}   {y}/.( +.\\{z}   ",
        f"{z}        {y}o{z}                             {b}.{z}                   {b}.{z}      {y}\\ (  */{z}  ",
        f"{z}         {y}.{z}              {b}.{z}                  {b}.{z}           {b}.{z}          {y}`-`-'{z}    ",
        f"{z}          {y}0{z}     {b}.{z}                                                          ",
        f"{z}                 {b}.{z}          {b}.{z}                 {a},{z}                {a},{z}    {a},{z}      ",
        f"{z} {b}.{z}          {y}\\ {z}         {b}.{z}                         {b}.{z}                         ",
        f"{z}      {b}.{z}      {y}\\ {z}  {a},{z}                                                         ",
        f"{z}   {b}.{z}          {y}o{z}     {b}.{z}                 {b}.{z}                   {b}.{z}            {b}.{z}   ",
        f"{z}     {b}.{z}         {y}\\ {z}                {a},{z}             {b}.{z}                {b}.{z}          ",
        f"{z}               {y}#\\##\\#{z}      {b}.{z}                              {b}.{z}        {b}.{z}       ",
        f"{z}             {y}#  #O##\\###{z}           {w}_{z}    {b}.{z}                        {b}.{z}         ",
        f"{z}   {b}.{z}        {y}#*#  #\\##\\###{z}      {w}_  / |{z}      {b}.{z}        {b}.{z}  {a}*{z}         {w}_{z}    {a},{z}    ",
        f"{z}        {b}.{z}   {y}##*#  #\\##\\##{z}     {w}| \\_| |{z}                           {w}| | __ {z}    ",
        f"{z}      {b}.{z}      {y}##*#  #o##\\#{z}   {w}_ |     |{z}                   {w}_       | |/  |{z} {b}.{z}  ",
        f"{z}          {b}.{z}     {y}*#  #\\#{z}    {w}| \\      |{z}      {p}____{z}        {w}| |     /  |    \\{z}  ,",
        f"{z}                      {y}\\ {z}   {w}|  |     \\ {z}   {r}+{p}/_\\/_\\{r}+{z}      {w}| |    /   |     \\{z}  ",
        f"{z}{w}____{g}^{n}/\\___{g}^{w}--____/\\____{y}O{w}__/____\\--{g}...{w}\\___ {p}\\_||_/{w} ___{g}...{w}|__\\-..|____\\____/__",
        f"{z}{n}   /\\^   {g}^  ^    ^{n}           .     .     {p}|_|__|_|{n}         .        .       ",
        f"{z}{n}         --           -            --  -{p}_/ /__\\ \\_{n}     ---   __       {g}^{n}    ",
        f"{z}{w}   --  __                      ___-- .    .      .                 --  __  ",
    )


    print()


def fin() -> None:
    print(n, end='')


# print_top_padding()
show_banner()
fin()


#                 .                                            .        
#      *   .                  .              .        .   *          .
#   .         .                     .       .           .      .        .
#         o                             .                   .

#          .              .                  .           .
#           0     .
#                  .          .                 ,                ,    ,
#  .          \          .                         .

#       .      \   ,
#    .          o     .                 .                   .            .
#      .         \                 ,             .                .
#                #\##\#      .                              .        .

#              #  #O##\###                .                        .
#    .        #*#  #\##\###                       .                     ,
#         .   ##*#  #\##\##               .                     .
#       .      ##*#  #o##\#         .                             ,       .

#           .     *#  #\#     .                    .             .          ,
#                       \          .                         .
# ____^/\___^--____/\____O______________/\/\---/\___________---______________
#    /\^   ^  ^    ^                  ^^ ^  '\ ^          ^       ---

#          --           -            --  -      -         ---  __       ^
#    --  __                      ___--  ^  ^                         --  __
