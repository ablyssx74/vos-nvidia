/* Opens the setup in a Terminal: what the Deskbar's menu and the package manager's "Open" start. */
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <unistd.h>

int main(void)
{
	/* Terminal has to be a new program: in this one, which the launch roster already knows as starting up, it opens its
	 * window before it reads what it is to run, and runs a plain shell. */
	const pid_t child = fork();
	if (child < 0) {
		perror("vos-nvidia: cannot start Terminal");
		return 1;
	}
	if (child > 0)
		return 0;
	setsid();
	execl("/system/apps/Terminal", "Terminal", "-t", "NVIDIA Driver Setup", "/usr/lib/vos-nvidia/vos-nvidia", (char *)NULL);
	perror("vos-nvidia: cannot open Terminal");
	_exit(1);
}
