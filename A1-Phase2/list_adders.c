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

    /* Ensure lists are initialized only once */
    if (!initialized) {
        for (i = 0; i < MAX_LIST; i++) {
            lists[i].head = NULL;
            lists[i].tail = NULL;
            lists[i].current = NULL;
            lists[i].count = 0;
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

int ListCount(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListCount\", null list acquired. \n"); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListCount argument(s)\" \n");
	}
	return 0;

}

int ListAdd(LIST* list, void* item) {
    NODE *newNode;	

    if (list == NULL) {
        printf("Error in procedure \"ListAdd\", null list acquired.\n");
        return -1;
    }

    if (item == NULL) {
        printf("Error in procedure \"ListAdd\", null item acquired.\n");
        return -1;
    }

    if (list->count >= MAX_NODE) {
        printf("Error in procedure \"ListAdd\", Maximum number of nodes reached.\n");
        return -1;
    }

    newNode = &list->nodes[list->count];

    newNode->item = item;
    newNode->next = (list->current != NULL) ? list->current->next : NULL;
    newNode->prev = list->current;

    if (list->current != NULL) {
        list->current->next = newNode;
    }

    list->current = newNode;

    if (list->head == NULL) {
        list->head = newNode;
    }

    if (list->tail == NULL) {
        list->tail = newNode;
    }

    list->count++;

    return 0;
}


int ListInsert(LIST* list, void* item){
	if (list == NULL){
	    printf("Error in procedure \"ListInsert\", null list acquired. \n"); 
	}		
	if (item == NULL){
	    printf("Error in procedure \"ListInsert\", null item acquired. \n"); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListInsert argument(s)\" \n"); 
	}
	return 0;

}

int ListAppend(LIST* list, void* item){
	if (list == NULL){
	    printf("Error in procedure \"ListAppend\", null list acquired. \n"); 
	}		
	if (item == NULL){
	    printf("Error in procedure \"ListAppend\", null item acquired. \n"); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListAppend argument(s)\" \n"); 
	}
	return 0;	

}

int ListPrepend(LIST* list, void* item){
	if (list == NULL){
	    printf("Error in procedure \"ListPrepend\", null list acquired. \n"); 
	}		
	if (item == NULL){
	    printf("Error in procedure \"ListPrepend\", null item acquired. \n"); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListPrepend argument(s)\" \n"); 
	}
	return 0;	

}


void ListConcat(LIST* list1, LIST* list2){
	if (list1 == NULL){
	    printf("Error in procedure \"ListConcat\", null list acquired. \n"); 
	}		
	if (list2 == NULL){
	    printf("Error in procedure \"ListConcat\", null list acquired. \n"); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListConcat argument(s)\"\n "); 
	}
}
