/*
 * The main() of qemu-system. It calls qemu_system_main() and lives in a file of
 * its own, so that a program which links QEMU into itself can leave it out.
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "qemu/osdep.h"
#include "qemu-main.h"

#ifdef CONFIG_SDL
/*
 * SDL insists on wrapping the main() function with its own implementation on
 * some platforms; it does so via a macro that renames our main function, so
 * <SDL.h> must be #included here even with no SDL code called from this file.
 */
#include <SDL.h>
#endif

int main(int argc, char **argv)
{
    return qemu_system_main(argc, argv);
}
