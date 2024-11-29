#include <linux/module.h>
#include <linux/fs.h>
#include <linux/uaccess.h
#include <linux/cdev.h>
#include <linux/slab.h>
#include <linux/mutex.h>

#define DEVICE_NAME "fifo"
#define BUFFER_SIZE 1024
#define NUM_MINORS 2

struct fifo_buffer {
    char buffer[FIFO_BUFFER_SIZE];
    int head;
    int tail;
    int count;
    bool open_read;
    bool open_write;
};


static struct fifo_buffer fifos[N];

static int fifo_open(struct inode *inode, struct file *file);
static int fifo_release(struct inode *inode, struct file *file);
static ssize_t fifo_read(struct file *file, char __user *buf, size_t count, loff_t *offset);
static ssize_t fifo_write(struct file *file, const char __user *buf, size_t count, loff_t *offset);


static int fifo_open(struct inode *inode, struct file *file) {
    int minor = iminor(inode);
    int index = minor / 2;

    if (index >= N) return -ENODEV;

    struct fifo_buffer *fifo = &fifos[index];
    if (minor % 2 == 0) {
        if (fifo->open_write) return -EBUSY;
        fifo->open_write = true;
    } else {
        if (fifo->open_read) return -EBUSY;
        fifo->open_read = true;
    }

    file->private_data = fifo;
    return 0;
}


static int fifo_release(struct inode *inode, struct file *file) {
    struct fifo_buffer *fifo = file->private_data;
    if (iminor(inode) % 2 == 0)
        fifo->open_write = false;
    else
        fifo->open_read = false;
    return 0;
}
