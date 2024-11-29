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

