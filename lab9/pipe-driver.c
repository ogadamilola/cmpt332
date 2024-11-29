#include <linux/module.h>
#include <linux/fs.h>
#include <linux/uaccess.h
#include <linux/cdev.h>
#include <linux/slab.h>
#include <linux/mutex.h>

#define DEVICE_NAME "fifo"
#define BUFFER_SIZE 1024
#define NUM_MINORS 2

struct fifo_device {
    char buffer[BUFFER_SIZE];
    size_t read_ptr;
    size_t write_ptr;
    size_t data_count;
    struct mutex lock;
};