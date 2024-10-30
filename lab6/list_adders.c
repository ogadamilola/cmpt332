/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>

LIST *ListCreate() {
    static LIST lists[MAX_LIST];
    static int initialized = 0;   
    static int available_list_index = 0;
    int i;
    int j;

    /* Ensures lists are initialized only once */
    if (!initialized) {
        for (i = 0; i < MAX_LIST; i++) {
            lists[i].head = NULL;
            lists[i].tail = NULL;
            lists[i].current = NULL;
            lists[i].count = 0;

	    for (j = 0; j < MAX_NODE; j++) {
                lists[i].nodes[j].item = NULL;
                lists[i].nodes[j].next = NULL;
                lists[i].nodes[j].prev = NULL;
            }
        }
        initialized = 1;
    }

    /* Check if there are available lists */
    if (available_list_index < MAX_LIST) {
        return &lists[available_list_index++];
    } else {
        printf("Error: No available list slots.\n");
        return NULL;
    }
}


int ListAdd(LIST* list, void* item) {
	NODE *new_node;

	if (list == NULL) {
		printf("Error in procedure \"ListAdd\", null list acquired.\n");
		return -1;
	}

	if (item == NULL) {
		printf("Error in procedure \"ListAdd\", null item acquired.\n");
		return -1;
	}

	if (list->count >= MAX_NODE) {
		printf("Error in procedure \"ListAdd\", "\
                 "Max number of nodes reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
	new_node->item = item;

	/* If pointer is at tail or list is empty insert at tail */
	if (list->count == 0) {
		new_node->next = NULL;
		new_node->prev = NULL;

		list->head = new_node;
		list->tail = new_node;

	} else if (list->current == list->tail) {
		new_node->next = NULL;
		new_node->prev = list->current;

		list->current->next = new_node;
		list->tail = new_node;

		/* Else set pointers as normal */
	} else {
		new_node->prev = list->current;
		new_node->next = list->current->next;

		list->current->next->prev = new_node;
		list->current->next = new_node;
	}

	list->current = new_node;

	list->count++;

	return 0;
}



int ListInsert(LIST* list, void* item){
	NODE *new_node;
	if (list == NULL) {
		printf("Error in procedure \"ListInsert\", null list acquired.\n");
		return -1;
	}

	if (item == NULL) {
		printf("Error in procedure \"ListInsert\", null item acquired.\n");
		return -1;
	}

	if (list->count >= MAX_NODE) {
		printf("Error in procedure \"ListAdd\", Max number of nodes "
                "reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
	new_node->item = item;

    /* If pointer is at head or list is empty insert at head */
    if (list->count == 0) {
        new_node->next = NULL;
        new_node->prev = NULL;

        list->head = new_node;
        list->tail = new_node;

    } else if (list->current == list->head) {
    	new_node->next = list->head;
    	new_node->prev = NULL;

    	list->current->prev = new_node;
    	list->head = new_node;

    /* Else set pointers as normal */
    } else {
    	new_node->next = list->current;
    	new_node->prev = list->current->prev;

    	list->current->prev->next = new_node;
    	list->current->prev = new_node;
    }

    list->current = new_node;

    list->count++;

	return 0;
}

int ListAppend(LIST* list, void* item){
	NODE *new_node;
	if (list == NULL){
	    printf("Error in procedure \"ListAppend\", null list acquired. \n");
        return -1;
	}		
	if (item == NULL){
        printf("Error in procedure \"ListAppend\", null item acquired. \n");
        return -1;
	}

	if (list->count >= MAX_NODE) {
		printf("Error in procedure \"ListAdd\", Max number of nodes "
			   "reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
	new_node->item = item;
	new_node->next = NULL;

	/* If list empty set as head and tail */
	if (list->count == 0) {
		new_node->prev = NULL;

		list->head = new_node;
        list->tail = new_node;

	/* Else set pointers for new tail */
	} else {
		new_node->prev = list->tail;

		list->tail->next = new_node;
		list->tail = new_node;
    }

	list->count++;
	list->current = new_node;

	return 0;
}

int ListPrepend(LIST* list, void* item){
	NODE *new_node;
	if (list == NULL){
	    printf("Error in procedure \"ListPrepend\", null list acquired. "
			    "\n");
        return -1;
	}		
	if (item == NULL){
	    printf("Error in procedure \"ListPrepend\", null item acquired. "
			    "\n");
        return -1;
	}

	if (list->count >= MAX_NODE) {
		printf("Error in procedure \"ListAdd\", Max number of nodes "
                "reached.\n");
		return -1;
	}

	list->current = list->head;


	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
	new_node->item = item;

	/* If pointer is at tail or list is empty insert at tail */
	if (list->count == 0) {
		new_node->next = NULL;
		new_node->prev = NULL;

		list->head = new_node;
		list->tail = new_node;

	} else if (list->current == list->tail) {
		new_node->next = NULL;
		new_node->prev = list->current;

		list->current->next = new_node;
		list->tail = new_node;

		/* Else set pointers as normal */
	} else {
		new_node->prev = list->current;
		new_node->next = list->current->next;

		list->current->next->prev = new_node;
		list->current->next = new_node;
	}

	list->current = new_node;

	list->count++;

	return 0;
}


void ListConcat(LIST* list1, LIST* list2) {
	if (list1 == NULL || list2 == NULL) {
		printf("Error in procedure \"ListConcat\", null list acquired.\n");
		return;
	}

	if (list2->count == 0) {
		printf("List2 is empty, nothing to concatenate.\n");
		return;
	}

	/* If list1 is empty, copy list2 to list1 */
	if (list1->count == 0) {
		list1->head = list2->head;
		list1->tail = list2->tail;
		list1->count = list2->count;
	} else {
		/* Connect the tail of list1 to the head of list2 */
		list1->tail->next = list2->head;
		list2->head->prev = list1->tail;
		list1->tail = list2->tail;
		list1->count += list2->count;
	}

	/* Reset list2 without freeing nodes or the list itself */
	list2->head = NULL;
	list2->tail = NULL;
	list2->count = 0;

}
