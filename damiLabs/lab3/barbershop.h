/* Dami Adetula ola746 11279065 */

#ifndef BARBERSHOP_H
#define BARBERSHOP_H

#include <os.h>
#include <synch.h>
#include <stdlib.h>
#include <stdio.h>

extern int waiting;         
extern int customers;        
extern int maxChairs;        
extern int mutex;            
extern int customerReady;    
extern int barberReady;      
extern int leaveShop;        

void barber();
void customer(int id);       
int start(int numChairs, int numCustomers);

#endif
