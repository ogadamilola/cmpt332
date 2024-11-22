/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef LIST_H
#define LIST_H

#define MAX_LIST 10
#define MAX_NODE 10000

typedef struct NODE {
    void *item;
    struct NODE *next;
    struct NODE *prev;
} NODE;

typedef struct LIST {
    NODE nodes[MAX_NODE]; /* Preallocated static array of nodes */
    NODE *head;
    NODE *tail;
    NODE *current;
    int count;
} LIST;

typedef int (*Comparator) (void*, void*);

LIST* ListCreate();
int ListCount(LIST*);
void *ListFirst(LIST*);
void *ListLast(LIST*);
void *ListNext(LIST*);
void *ListPrev(LIST*);
void *ListCurr(LIST*);
int ListAdd(LIST*, void*);
int ListInsert(LIST*, void*);
int ListAppend(LIST*, void*);
int ListPrepend(LIST*, void*);
void *ListRemove(LIST*);
void ListConcat(LIST*, LIST*);
void ListFree(LIST*, void(*) (void*));
void *ListTrim(LIST*);
void *ListSearch(LIST*, int(*)(void*, void*), void*);


#endif
