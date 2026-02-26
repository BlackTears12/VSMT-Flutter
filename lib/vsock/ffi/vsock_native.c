#include <stdint.h>
#include <sys/socket.h>
#include <linux/vm_sockets.h>
#include <unistd.h>
#include <fcntl.h>
#include <stddef.h>

int vsock_connect(unsigned int cid, unsigned int port) {
    int fd = socket(AF_VSOCK, SOCK_STREAM, 0);
    if (fd < 0) {
        return -1;
    }
    
    // Set non-blocking so we don't hang the Dart thread
    fcntl(fd, F_SETFL, O_NONBLOCK);

    struct sockaddr_vm addr = {0};
    addr.svm_family = AF_VSOCK;
    addr.svm_cid = cid;
    addr.svm_port = port;

    int cn = connect(fd, (struct sockaddr *)&addr, sizeof(addr));
    if(cn < 0) {
        return -1;
    }

    return fd; 
}

int vsock_read(int fd, uint8_t* buffer, int max_len) {
    return read(fd, buffer, max_len);
}

int vsock_write(int fd, uint8_t* data, int len) {
    return write(fd, data, len);
}

void vsock_close(int fd) {
    close(fd);
}